module "network" {
  source             = "../../modules/network"
  name               = "ecs-blue-green-dev"
  single_nat_gateway = var.single_nat_gateway
}