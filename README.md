# ecs-blue-green-deploy

Blue/green and canary deployments on ECS Fargate with automatic rollback on CloudWatch alarms. Built with Terraform and GitHub Actions (OIDC).

## What it proves

A bad release is stopped by the platform, not by a person. A deliberately broken version, where half of its requests return 500, was caught by a CloudWatch alarm and rolled back by ECS with no human action. 58 of 4,500 requests failed (1.29%), all of them inside the 10% canary slice. Once the alarm fired, traffic was back on the previous version within 12 seconds, and the whole rollback finished about 6 minutes after the bad deploy started.

A healthy release goes through untouched. Under steady load (k6, 5 requests per second for 20 minutes), a canary release completed in 12 minutes 25 seconds with 0 of 6,000 requests failed and a p95 latency of 44 ms. Killing a running task under load dropped 0 of 380 requests, and the replacement registered in 41 seconds. The whole environment rebuilds from code in about 2 minutes 15 seconds.

## Architecture

![Architecture diagram](docs/architecture.webp)

The network is a VPC spread across two availability zones in ap-southeast-1. The Application Load Balancer sits in the public subnets. The application runs as ARM64 Fargate tasks in private subnets, behind two target groups, blue and green, that swap roles on every deployment. Tasks reach the internet through a NAT gateway: one in dev, and one per availability zone in prod's plan-only environment.

Images live in ECR with immutable tags, and every tag is a git SHA. Terraform state is in S3 with native locking, so no DynamoDB table is needed. GitHub Actions authenticates to AWS through OIDC with separate plan and deploy roles, and no access keys are stored anywhere.

Two CloudWatch alarms watch the ALB: the 5xx rate and the p95 latency. Both are wired to ECS, which rolls the deployment back when either fires, and to an SNS topic that sends an email.

## How a release works

Merging a change under `app/` starts the release. The pipeline builds an ARM64 image tagged with the git SHA, registers a new task definition, and updates the service. ECS then shifts 10% of traffic to the new version for 5 minutes, moves to 100%, and bakes for 5 more minutes before draining the old tasks. The ALB records the canary as listener weights of 900:100, which are relative shares and not percentages.

A config-only release skips the build and redeploys the image that is already running. Trigger it with `gh workflow run deploy.yml -f fail_rate=<VALUE>`. This is how the broken release in the tests was produced.

The pipeline watches the deployment to the end and fails if ECS rolls back. A red run means the release did not ship.

## Automatic rollback, measured

All times are PHT. The bad deployment started at 13:50:06. The canary took 10% of traffic between 13:51:10 and 13:51:25. The alarm fired at 13:55:36 on the 13:52 minute, at 3.0% errors against a 2% threshold. Traffic was back on the previous version by 13:55:48, and ECS reported the rollback complete at 13:56:24.

The error rate breached in the first full canary minute, but that ALB datapoint reached CloudWatch about 2.5 minutes after the minute closed. Detection is therefore bounded by the 60-second ALB metric period plus delivery lag, not by ECS. ECS acted within seconds of the alarm. The slow part is learning that something is wrong.

The `/health` endpoint stayed healthy the whole time. The broken release failed on real requests while still passing its health check, which is exactly why health checks alone would never have caught it.

## Design decisions

Full ADRs will be published in `docs/adr/`. The short version:

- Fargate over EC2 and EKS: there are no hosts to patch and no control plane to run for a single service.
- ECS-native deployments over CodeDeploy: canary, bake time and alarm rollback are built into the ECS service, so there is one less service and one less set of IAM roles.
- Canary over all-at-once blue/green: a bad release reaches 10% of requests instead of all of them.
- One NAT gateway in dev, one per availability zone in prod: dev saves money and accepts a single point of failure, prod does not.
- GitHub OIDC over long-lived keys: there is nothing stored to leak or rotate, and roles are tied to the repository and branch.
- ALB-level rollback alarms on 5xx rate and p95 latency: the target groups swap every deploy, so alarms attached to one target group would watch the wrong one. The p95 catches a slow canary that an average would hide.
- Terraform owns infrastructure while the pipeline owns releases: `terraform plan` reports no changes after deployments, including in CI.

## Repository layout

`app/` holds the small Node.js service and its Dockerfile. `infra/` holds all Terraform: `bootstrap/` creates the state bucket, ECR repository, GitHub OIDC roles and a monthly budget, and is applied once from a laptop; `envs/dev/` and `envs/prod/` compose the environments; `modules/` contains the reusable pieces (network, alb, ecr, ecs-service, observe). `.github/workflows/` has the pipelines: `deploy.yml` for releases, `pr.yml` for Terraform plans on pull requests, and `oidc-smoke.yml` for checking the role trust. `scripts/` holds the k6 load script.

## Run it yourself

You need Terraform 1.11 or newer, the AWS CLI, the GitHub CLI, Docker with buildx, and k6.

Terraform variable files are not committed, by design. For bootstrap, set `github_owner`, `github_owner_id`, `github_repo`, `github_repo_id`, `state_bucket_suffix` and `create_oidc_provider` in a local `terraform.tfvars`. For each environment, set `image_tag`, either in a local `terraform.tfvars` or with `-var` as in the steps below. Export `TF_VAR_alert_email` in your shell. Two details in the variable files are easy to miss: `github_repo` defaults to `ecs-blue-green-deploy`, so it only needs setting if your repository has another name, and bootstrap also requires `alert_email` for its budget notifications, which the same `TF_VAR_alert_email` covers. The `backend.tf` files in `bootstrap/`, `envs/dev/` and `envs/prod/` name the state bucket directly, so edit them to match your `state_bucket_suffix`. The `envs/prod` environment is plan-only and is never applied.

1. Apply bootstrap from your laptop. It creates the state bucket that its own backend points to, so apply once with the backend file moved aside, then migrate the state. Bootstrap is never destroyed.

```bash
export TF_VAR_alert_email=<YOUR_EMAIL>
cd infra/bootstrap
mv backend.tf backend.tf.off
terraform init
terraform apply
mv backend.tf.off backend.tf
terraform init -migrate-state
```

2. Build and push the first image to ECR.

```bash
export IMAGE_TAG=$(git rev-parse --short HEAD)
export REGISTRY=<YOUR_ACCOUNT_ID>.dkr.ecr.ap-southeast-1.amazonaws.com
docker login --username AWS --password "$(aws ecr get-login-password --region ap-southeast-1)" $REGISTRY
docker buildx build --platform linux/arm64 --provenance=false --build-arg APP_VERSION=v1 -t $REGISTRY/blue-green-app:$IMAGE_TAG --push app/
```

3. Apply the dev environment, with `image_tag` set to the tag you just pushed. Confirm the SNS subscription from the email AWS sends you, or the alarm emails will not arrive.

```bash
cd infra/envs/dev
terraform init
terraform apply -var image_tag=$IMAGE_TAG
terraform output alb_dns_name
```

4. Set the repository variable and secrets the workflows read. The account ID is a secret so GitHub masks it in public logs.

```bash
gh secret set AWS_ACCOUNT_ID --body <YOUR_ACCOUNT_ID>
gh variable set IMAGE_TAG --body $IMAGE_TAG
gh secret set ALERT_EMAIL --body <YOUR_EMAIL>
```

5. Ship a release through a pull request that touches `app/`, for example a version bump in `app/package.json`. The merge to main starts the canary.

```bash
git switch -c feat/release-test
git add app
git commit -m "bump app version"
git push -u origin feat/release-test
gh pr create --fill
gh pr merge --squash
```

6. Trigger a bad release while k6 runs against the ALB. Start k6 in one terminal and the workflow in another, then watch ECS roll back.

```bash
k6 run -e ALB=<ALB_DNS_NAME> -e DURATION=20m scripts/load.js
```

```bash
gh workflow run deploy.yml -f fail_rate=0.5
```

7. Destroy dev when you are done. Leave bootstrap alone.

```bash
cd infra/envs/dev
terraform destroy -var image_tag=$IMAGE_TAG
```

## Cost

This runs on a self-funded personal account, so dev is destroyed after every session. The NAT gateway and the ALB are the main hourly costs while it is up. Bootstrap costs cents per month. Bootstrap also sets a monthly AWS budget with email alerts.

## Limitations and next steps

The service is HTTP only, with no domain or TLS. Infrastructure applies run from a laptop for now, even though an apply role exists for CI.

Detection is slow. A bad canary is caught about 5 minutes after the deploy starts, and during that time the canary slice is serving the bad version. The fix is ECS lifecycle hooks with a test listener, which validate a release before any user sees it.

There is no dashboard yet. The alarms have no descriptions, so the alert email says little about what to do. The 2% error threshold has a thin margin at low traffic, where a handful of failed requests in a minute can trip it or hide behind a small request count.
