output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = module.ecr.repository_url
}

output "ecr_repository_name" {
  description = "Name of the ECR repository"
  value       = module.ecr.repository_name
}

output "ecs_cluster_name" {
  description = "Name of the ECS cluster"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "Name of the ECS service"
  value       = module.ecs.service_name
}

output "deployment_instructions" {
  description = "Instructions to build and deploy the application"
  value = <<-EOT
    To deploy your application:
    
    1. Build your Docker image:
       docker build -t ${module.ecr.repository_url}:latest ./app
    
    2. Authenticate Docker to ECR:
       aws ecr get-login-password --region ${var.aws_region} | docker login --username AWS --password-stdin ${module.ecr.repository_url}
    
    3. Push the image to ECR:
       docker push ${module.ecr.repository_url}:latest
    
    4. Update the ECS service to deploy the new image:
       aws ecs update-service --cluster ${module.ecs.cluster_name} --service ${module.ecs.service_name} --force-new-deployment --region ${var.aws_region}
    
    5. Get the public IP of your running task:
       aws ecs list-tasks --cluster ${module.ecs.cluster_name} --service ${module.ecs.service_name} --region ${var.aws_region}
  EOT
}
