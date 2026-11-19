resource "aws_iam_role" "github" {
  for_each             = local.role_subjects
  name                 = "ecs-blue-green-gha-${each.key}"
  assume_role_policy   = data.aws_iam_policy_document.trust[each.key].json
  max_session_duration = 3600
}

locals {
  account_id  = data.aws_caller_identity.current.account_id
  dev_roles   = "arn:aws:iam::${local.account_id}:role/ecs-blue-green-dev-*"
  dev_service = "arn:aws:ecs:ap-southeast-1:${local.account_id}:service/ecs-blue-green-dev/ecs-blue-green-dev-app"
}

resource "aws_iam_role_policy_attachment" "plan_readonly" {
  role       = aws_iam_role.github["plan"].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

data "aws_iam_policy_document" "plan_lock" {
  statement {
    actions = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = [
      "${aws_s3_bucket.state.arn}/dev/terraform.tfstate.tflock",
      "${aws_s3_bucket.state.arn}/prod/terraform.tfstate.tflock",
    ]
  }
}

resource "aws_iam_role_policy" "plan_lock" {
  name   = "terraform-lock"
  role   = aws_iam_role.github["plan"].id
  policy = data.aws_iam_policy_document.plan_lock.json
}

data "aws_iam_policy_document" "apply" {
  statement {
    sid       = "ServicesInRegion"
    actions   = ["ec2:*", "elasticloadbalancing:*", "ecs:*", "logs:*", "cloudwatch:*", "sns:*"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "aws:RequestedRegion"
      values   = ["ap-southeast-1"]
    }
  }

  statement {
    sid = "ManageDevRoles"
    actions = [
      "iam:CreateRole", "iam:DeleteRole", "iam:GetRole", "iam:TagRole", "iam:UntagRole",
      "iam:UpdateAssumeRolePolicy", "iam:ListRolePolicies", "iam:ListAttachedRolePolicies",
      "iam:ListInstanceProfilesForRole", "iam:PassRole",
    ]
    resources = [local.dev_roles]
  }

  statement {
    sid       = "AttachOnlyTwoAwsPolicies"
    actions   = ["iam:AttachRolePolicy", "iam:DetachRolePolicy"]
    resources = [local.dev_roles]
    condition {
      test     = "ArnEquals"
      variable = "iam:PolicyARN"
      values = ["arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy",
      "arn:aws:iam::aws:policy/AmazonECSInfrastructureRolePolicyForLoadBalancers", ]
    }
  }
  statement {
    sid       = "StateBucketList"
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.state.arn]
  }

  statement {
    sid       = "DevState"
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${aws_s3_bucket.state.arn}/dev/terraform.tfstate"]
  }

  statement {
    sid       = "DevLock"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.state.arn}/dev/terraform.tfstate.tflock"]
  }
}

resource "aws_iam_role_policy" "apply" {
  name   = "apply-dev"
  role   = aws_iam_role.github["apply"].id
  policy = data.aws_iam_policy_document.apply.json
}

data "aws_iam_policy_document" "deploy" {
  statement {
    sid       = "EcrLogin"
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    sid = "EcrPush"
    actions = [
      "ecr:BatchCheckLayerAvailability", "ecr:InitiateLayerUpload", "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload", "ecr:PutImage", "ecr:BatchGetImage", "ecr:DescribeImages",
    ]
    resources = [module.ecr.repository_arn]
  }

  statement {
    sid       = "TaskDefinitions"
    actions   = ["ecs:RegisterTaskDefinition", "ecs:DescribeTaskDefinition"]
    resources = ["*"]
  }

  statement {
    sid       = "DevService"
    actions   = ["ecs:UpdateService", "ecs:DescribeServices", "ecs:ListServiceDeployments"]
    resources = [local.dev_service]
  }

  statement {
    sid       = "ServiceDeployments"
    actions   = ["ecs:DescribeServiceDeployments"]
    resources = ["*"]
  }

  statement {
    sid     = "PassTaskRoles"
    actions = ["iam:PassRole"]
    resources = [
      "arn:aws:iam::${local.account_id}:role/ecs-blue-green-dev-task-exec",
      "arn:aws:iam::${local.account_id}:role/ecs-blue-green-dev-task",
    ]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs-tasks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role_policy" "deploy" {
  name   = "deploy-dev"
  role   = aws_iam_role.github["deploy"].id
  policy = data.aws_iam_policy_document.deploy.json
}

