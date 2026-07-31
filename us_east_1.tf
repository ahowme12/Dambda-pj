# ===================== 미국 (us-east-1) =====================

# 1. 네트워크 모듈
module "network_us" {
  count     = var.enable_us_region ? 1 : 0
  source    = "./modules/network"
  providers = { aws = aws.us_east_1 }

  vpc_cidr        = var.us_vpc_cidr
  region_name     = var.us_region_name
  aws_region      = var.us_aws_region
  public_subnets  = var.us_public_subnets
  private_subnets = var.us_private_subnets
}

# 2. ALB 모듈
module "alb_us" {
  count     = var.enable_us_region ? 1 : 0
  source    = "./modules/alb"
  providers = { aws = aws.us_east_1 }

  vpc_id             = module.network_us[0].vpc_id
  private_subnet_ids = module.network_us[0].private_subnet_ids
  region_name        = var.us_region_name
  container_port     = var.container_port

  vpc_link_security_group_id = module.api_gateway_us[0].vpc_link_security_group_id
}

# 3. API Gateway 모듈
module "api_gateway_us" {
  count     = var.enable_us_region ? 1 : 0
  source    = "./modules/api_gateway"
  providers = { aws = aws.us_east_1 }

  region_name        = var.us_region_name
  vpc_id             = module.network_us[0].vpc_id
  private_subnet_ids = module.network_us[0].private_subnet_ids

  alb_listener_arn = module.alb_us[0].listener_arn
}

# 4. S3 모듈
module "storage_us" {
  count     = var.enable_us_region ? 1 : 0
  source    = "./modules/storage"
  providers = { aws = aws.us_east_1 }

  region_name = var.us_region_name
}

# 5. 컴퓨트 모듈
module "compute_us" {
  count     = var.enable_us_region ? 1 : 0
  source    = "./modules/compute"
  providers = { aws = aws.us_east_1 }

  vpc_id             = module.network_us[0].vpc_id
  private_subnet_ids = module.network_us[0].private_subnet_ids

  alb_security_group_id = module.alb_us[0].security_group_id
  target_group_arn      = module.alb_us[0].target_group_arn

  region_name    = var.us_region_name
  aws_region     = var.us_aws_region
  container_port = var.container_port

  desired_count            = 0
  autoscaling_min_capacity = 0
  autoscaling_max_capacity = 5
}