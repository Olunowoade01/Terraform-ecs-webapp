# terraform.tfvars - Customize these values for your deployment

aws_region      = "us-east-1"
repository_name = "my-webapp-repo"
cluster_name    = "my-webapp-cluster"
image_tag       = "latest"
container_name  = "webapp"
container_port  = 3000
task_cpu        = "256"
task_memory     = "512"
desired_count   = 1
environment     = "dev"

environment_variables = [
  {
    name  = "NODE_ENV"
    value = "production"
  },
  {
    name  = "APP_PORT"
    value = "3000"
  }
]
