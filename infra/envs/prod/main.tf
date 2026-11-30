module "network" {
  source             = "../../modules/network"
  name               = "ecs-blue-green-prod"
  single_nat_gateway = var.single_nat_gateway
}

module "alb" {
  source                = "../../modules/alb"
  name                  = "ecs-blue-green-prod"
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.network.alb_security_group_id
  deletion_protection   = true
}

module "observe" {
  source         = "../../modules/observe"
  name           = "ecs-blue-green-prod-app"
  alb_arn_suffix = module.alb.alb_arn_suffix
  alert_email    = var.alert_email
}

module "ecs_service" {
  source                       = "../../modules/ecs-service"
  name                         = "ecs-blue-green-prod"
  image_tag                    = var.image_tag
  log_group_name               = module.observe.log_group_name
  private_subnet_ids           = module.network.private_subnet_ids
  task_security_group_id       = module.network.task_security_group_id
  blue_target_group_arn        = module.alb.blue_target_group_arn
  green_target_group_arn       = module.alb.green_target_group_arn
  production_listener_rule_arn = module.alb.production_listener_rule_arn
  alarm_names                  = module.observe.alarm_names
}