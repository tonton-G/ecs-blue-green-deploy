module "network" {
  source             = "../../modules/network"
  name               = "ecs-blue-green-dev"
  single_nat_gateway = var.single_nat_gateway
}

module "alb" {
  source                = "../../modules/alb"
  name                  = "ecs-blue-green-dev"
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.network.alb_security_group_id
}

module "observe" {
  source = "../../modules/observe"
  name   = "ecs-blue-green-dev-app"
}