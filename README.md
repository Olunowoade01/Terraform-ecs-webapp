# Dynamic Web App on AWS with Terraform, Docker, ECR, and ECS

This project demonstrates hosting a dynamic web application on AWS using Terraform modules, Docker containers, Amazon ECR, and Amazon ECS.

## Project Summary

This mini project showcases the deployment of a containerized web application on AWS using Infrastructure as Code (IaC) principles. The project involves:

- **Modular Terraform Configuration**: Created reusable Terraform modules for Amazon ECR and ECS to promote code reusability and maintainability
- **Containerization**: Dockerized a Node.js Express web application for consistent deployment across environments
- **AWS Services Integration**: Leveraged multiple AWS services including ECR (container registry), ECS Fargate (serverless container orchestration), VPC (networking), IAM (security), and CloudWatch (monitoring)
- **Infrastructure Automation**: Automated the provisioning of cloud infrastructure using Terraform, eliminating manual configuration
- **DevOps Best Practices**: Implemented security best practices including non-root container users, vulnerability scanning, least-privilege IAM roles, and proper resource cleanup


## Project Screenshots

![Project Setup](./img/1%20create%20a%20project%20direct.png)
*Creating the project directory structure*

![Terraform Modules](./img/2%20create%20modules:Ecr%20and%20Ecs.png)
*Creating ECR and ECS modules*

![Configuration](./img/3%20creating%20all%20my%20configuration%20and%20adding%20script%20to%20each%20one%20.png)
*Adding configuration scripts*

![Terraform Init](./img/4%20test%20ruuning%20my%20script%20to%20see%20if%20it%20was%20working%20using%20terraform%20init%20.png)
*Testing with Terraform init*

![VPC Error](./img/5%20error%20seeing%20while%20using%20terraform%20apply%20.png)
*Initial error with default VPC*

![VPC Fixed](./img/6%20error%20fixed%20then%20try%20agai%20using%20terraform%20paln%20after%20creating%20new%20VPC%20with%20CIDR%20.png)
*Fixed by creating custom VPC*

![Terraform Apply Success](./img/7%20Project%20now%20working%20properly%20after%20using%20terraform%20apply%20.png)
*Successfully applied Terraform configuration*

![Docker Build](./img/8%20deploying%20application%20first%20with%20docker%20.png)
*Building Docker image*

![Docker ECR Login](./img/9%20attaching%20aws%20with%20mny%20docker%20.png)
*Authenticating Docker with ECR*

![Docker Push](./img/10%20push%20my%20ducker%20.png)
*Pushing Docker image to ECR*

![Connection Error](./img/11%20add%20an%20error%20while%20trying%20to%20text%20run%20on%20browswer%20.png)
*Platform compatibility error*

![Error Fixed](./img/12%20fixed%20error%20.png)
*Fixed by building for linux/amd64 platform*

![ECS Running](./img/13%20to%20check%20if%20aws%20is%20running%20.png)
*Checking ECS service status*

![Get IP Address](./img/14%20to%20get%20my%20aws%20ip%20address%20.png)
*Getting the public IP address*

![App Running](./img/15%20ip%20address%20running%20smoohly%20.png)
*Web app running successfully!*

## Project Structure

```
terraform-ecs-webapp/
├── main.tf                 # Root Terraform configuration
├── variables.tf            # Root variables
├── outputs.tf              # Root outputs
├── terraform.tfvars        # Variable values (customize this)
├── app/                    # Web application
│   ├── index.js           # Node.js Express app
│   ├── package.json       # Node.js dependencies
│   ├── Dockerfile         # Docker configuration
│   └── .dockerignore      # Docker ignore file
└── modules/
    ├── ecr/               # ECR module
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── ecs/               # ECS module
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

## Prerequisites

1. **AWS Account** with proper credentials configured
2. **AWS CLI** installed and configured
3. **Terraform** (v1.0+) installed
4. **Docker** installed
5. **Node.js** (for local testing)

## Quick Start

### Step 1: Configure AWS Credentials

```bash
aws configure
```

### Step 2: Initialize Terraform

```bash
cd terraform-ecs-webapp
terraform init
```

### Step 3: Review and Customize Variables

Edit `terraform.tfvars` to customize your deployment:

```hcl
aws_region      = "us-east-1"
repository_name = "my-webapp-repo"
cluster_name    = "my-webapp-cluster"
```

### Step 4: Plan and Apply Infrastructure

```bash
# Review the plan
terraform plan

# Apply the configuration
terraform apply
```

### Step 5: Build and Push Docker Image

After Terraform creates the infrastructure:

```bash
# Get ECR repository URL from Terraform output
ECR_URL=$(terraform output -raw ecr_repository_url)

# Build the Docker image (use --platform flag for Mac/Apple Silicon)
docker build --platform linux/amd64 -t $ECR_URL:latest ./app

# Authenticate Docker to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin $ECR_URL

# Push the image
docker push $ECR_URL:latest
```

### Step 6: Deploy to ECS

```bash
# Get cluster and service names
CLUSTER_NAME=$(terraform output -raw ecs_cluster_name)
SERVICE_NAME=$(terraform output -raw ecs_service_name)

# Force new deployment
aws ecs update-service --cluster $CLUSTER_NAME --service $SERVICE_NAME --force-new-deployment
```

### Step 7: Access Your Application

```bash
# Get the task's public IP
aws ecs list-tasks --cluster $CLUSTER_NAME --service $SERVICE_NAME

# Then describe the task to get the network interface and public IP
TASK_ARN=$(aws ecs list-tasks --cluster $CLUSTER_NAME --service $SERVICE_NAME --query 'taskArns[0]' --output text)
aws ecs describe-tasks --cluster $CLUSTER_NAME --tasks $TASK_ARN
```

Visit `http://<PUBLIC_IP>:3000` in your browser.

## Testing Locally

Before deploying, test the application locally:

```bash
cd app

# Install dependencies
npm install

# Run the app
npm start

# Visit http://localhost:3000
```

Or test with Docker:

```bash
cd app

# Build the image
docker build -t webapp:local .

# Run the container
docker run -p 3000:3000 webapp:local

# Visit http://localhost:3000
```

## Architecture

### Architecture Diagram

The project implements a modern cloud-native architecture:

```
┌─────────────────────────────────────────────────────────┐
│                        AWS Cloud                         │
│                                                          │
│  ┌────────────────────────────────────────────────────┐ │
│  │              VPC (10.0.0.0/16)                     │ │
│  │                                                    │ │
│  │  ┌──────────────────┐  ┌──────────────────┐      │ │
│  │  │  Public Subnet   │  │  Public Subnet   │      │ │
│  │  │  10.0.1.0/24     │  │  10.0.2.0/24     │      │ │
│  │  │  (AZ-1)          │  │  (AZ-2)          │      │ │
│  │  │                  │  │                  │      │ │
│  │  │  ┌────────────┐  │  │                  │      │ │
│  │  │  │ ECS Task   │  │  │                  │      │ │
│  │  │  │ (Fargate)  │◄─┼──┼─ Security Group  │      │ │
│  │  │  │            │  │  │   Port 3000      │      │ │
│  │  │  │ Container  │  │  │                  │      │ │
│  │  │  └────────────┘  │  │                  │      │ │
│  │  └──────────────────┘  └──────────────────┘      │ │
│  │            ▲                                      │ │
│  │            │                                      │ │
│  │    ┌───────┴────────┐                            │ │
│  │    │ Internet Gateway│                            │ │
│  │    └────────────────┘                            │ │
│  └────────────────────────────────────────────────────┘ │
│                                                          │
│  ┌─────────────────┐    ┌──────────────────┐           │
│  │   Amazon ECR    │    │   ECS Cluster    │           │
│  │  (Docker Images)│    │  (my-webapp-     │           │
│  │                 │    │   cluster)       │           │
│  └─────────────────┘    └──────────────────┘           │
│                                                          │
│  ┌─────────────────┐    ┌──────────────────┐           │
│  │   IAM Roles     │    │  CloudWatch Logs │           │
│  │  (Task Execution)│    │  (/ecs/cluster)  │           │
│  └─────────────────┘    └──────────────────┘           │
└─────────────────────────────────────────────────────────┘
```

### ECR Module
- Creates an Amazon ECR repository for storing Docker images
- Configures lifecycle policies to manage image retention
- Enables vulnerability scanning on push

### ECS Module
- Creates an ECS cluster using Fargate (serverless)
- Configures security groups for network access
- Sets up IAM roles for task execution
- Creates CloudWatch log groups for monitoring
- Defines ECS task definition with container configuration
- Deploys ECS service with desired task count

### Network Architecture
- Custom VPC with CIDR block 10.0.0.0/16
- Two public subnets across different availability zones for high availability
- Internet Gateway for public internet access
- Route tables configured for internet-bound traffic
- Security groups allowing HTTP traffic on port 3000

## Customization

### Modify the Web Application

Edit `app/index.js` to customize your web application.

### Change Container Resources

In `terraform.tfvars`:

```hcl
task_cpu    = "512"   # Increase CPU
task_memory = "1024"  # Increase memory
```

### Scale the Application

```hcl
desired_count = 3  # Run 3 tasks
```

### Add Environment Variables

```hcl
environment_variables = [
  {
    name  = "DATABASE_URL"
    value = "your-database-url"
  },
  {
    name  = "API_KEY"
    value = "your-api-key"
  }
]
```

## Cleanup & Avoiding AWS Charges ⚠️

**IMPORTANT:** To avoid ongoing charges, destroy all resources when you're done:

### Complete Cleanup Steps:

```bash
# 1. Stop the ECS service (prevents new tasks from starting)
aws ecs update-service --cluster my-webapp-cluster --service my-webapp-cluster-service --desired-count 0 --region us-east-1

# 2. Wait a few seconds for tasks to stop, then destroy everything with Terraform
terraform destroy

# Type 'yes' when prompted
```

### What Gets Deleted:
- ✅ ECS Cluster and Service
- ✅ ECS Task Definitions
- ✅ ECR Repository (including Docker images)
- ✅ VPC, Subnets, Internet Gateway
- ✅ Security Groups
- ✅ IAM Roles and Policies
- ✅ CloudWatch Log Groups

### Manual Cleanup (if needed):

If `terraform destroy` fails, manually delete resources:

```bash
# Delete ECR repository and images
aws ecr delete-repository --repository-name my-webapp-repo --force --region us-east-1

# Delete ECS service
aws ecs delete-service --cluster my-webapp-cluster --service my-webapp-cluster-service --force --region us-east-1

# Delete ECS cluster
aws ecs delete-cluster --cluster my-webapp-cluster --region us-east-1

# Then run terraform destroy again
terraform destroy
```

### Cost Breakdown:
- **ECS Fargate**: ~$0.04/hour per task (vCPU + memory)
- **ECR Storage**: ~$0.10/GB per month
- **Data Transfer**: First 100GB free, then $0.09/GB
- **CloudWatch Logs**: ~$0.50/GB ingested

**💡 Tip:** Always run `terraform destroy` after completing your project to avoid unexpected charges!

## Troubleshooting

### Common Issues and Solutions

#### 1. Default VPC Not Found
**Error**: `no matching EC2 VPC found`
**Solution**: The project now creates a custom VPC instead of relying on the default VPC.

#### 2. Platform Compatibility Error
**Error**: `image Manifest does not contain descriptor matching platform 'linux/amd64'`
**Solution**: Build Docker images with the platform flag:
```bash
docker build --platform linux/amd64 -t <ECR_URL>:latest ./app
```

#### 3. ECR Repository Not Empty
**Error**: `ECR Repository not empty`
**Solution**: The ECR module now includes `force_delete = true` to allow deletion with images.

#### 4. Connection Refused
**Error**: `ERR_CONNECTION_REFUSED` when accessing the app
**Solution**: 
- Ensure the Docker image was pushed to ECR successfully
- Verify the ECS task is running: `aws ecs describe-services --cluster <cluster> --services <service>`
- Check container logs: `aws logs tail /ecs/<cluster> --follow`

### Check ECS Service Status
```bash
aws ecs describe-services --cluster $CLUSTER_NAME --services $SERVICE_NAME
```

### View Container Logs
```bash
aws logs tail /ecs/$CLUSTER_NAME --follow
```

### Check Task Status
```bash
aws ecs describe-tasks --cluster $CLUSTER_NAME --tasks $TASK_ARN
```

### Get Public IP of Running Task
```bash
TASK_ARN=$(aws ecs list-tasks --cluster my-webapp-cluster --service my-webapp-cluster-service --region us-east-1 --query 'taskArns[0]' --output text)

aws ecs describe-tasks \
  --cluster my-webapp-cluster \
  --tasks $TASK_ARN \
  --region us-east-1 \
  --query 'tasks[0].attachments[0].details[?name==`networkInterfaceId`].value' \
  --output text | xargs -I {} aws ec2 describe-network-interfaces \
  --network-interface-ids {} \
  --region us-east-1 \
  --query 'NetworkInterfaces[0].Association.PublicIp' \
  --output text
```

## Cost Optimization

- Use Fargate Spot for non-production workloads
- Implement auto-scaling based on CPU/memory
- Set appropriate retention policies for CloudWatch logs
- Use ECR lifecycle policies to remove old images

## Security Best Practices

- ✅ Uses non-root user in Docker container
- ✅ Enables vulnerability scanning in ECR
- ✅ Implements least-privilege IAM roles
- ✅ Uses security groups to control access
- ✅ Enables CloudWatch Container Insights

## Next Steps

1. Add Application Load Balancer for production traffic
2. Implement auto-scaling policies
3. Set up CI/CD pipeline with GitHub Actions or Jenkins
4. Add RDS database for persistent storage
5. Implement blue/green deployments
6. Add custom domain with Route 53 and SSL certificate

## Resources

- [Terraform AWS Provider Documentation](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [Amazon ECS Documentation](https://docs.aws.amazon.com/ecs/)
- [Amazon ECR Documentation](https://docs.aws.amazon.com/ecr/)
- [Docker Documentation](https://docs.docker.com/)

## Project Completion

This project successfully demonstrates:
- ✅ Modular Infrastructure as Code with Terraform
- ✅ Container orchestration with Amazon ECS Fargate
- ✅ Docker image management with Amazon ECR
- ✅ AWS networking and security best practices
- ✅ Full application lifecycle from build to deployment to cleanup

## Author

**Tope Richard Olunowoade**  
DevOps Engineer in Training | Darey.io Cohort Project

