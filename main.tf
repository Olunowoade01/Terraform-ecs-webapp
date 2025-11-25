terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ECR Module - Creates Docker image repository
module "ecr" {
  source = "./modules/ecr"

  repository_name = var.repository_name
  environment     = var.environment
}

# ECS Module - Creates cluster and deploys the web app
module "ecs" {
  source = "./modules/ecs"

  cluster_name       = var.cluster_name
  ecr_repository_url = module.ecr.repository_url
  image_tag          = var.image_tag
  container_name     = var.container_name
  container_port     = var.container_port
  task_cpu           = var.task_cpu
  task_memory        = var.task_memory
  desired_count      = var.desired_count
  environment        = var.environment
  aws_region         = var.aws_region

  environment_variables = var.environment_variables
}
