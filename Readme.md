# Terraform AWS Deployment Assignment

**Project:** Deployment of Flask Backend and Express Frontend using Terraform

**Student:** Shivam

**Cloud Provider:** Amazon Web Services (AWS)

**Region:** ap-southeast-2 (Sydney)

## Project Overview

This project demonstrates infrastructure provisioning and application deployment on AWS using Terraform.

The project is divided into three parts.

### Part 1 – Single EC2 Deployment

- Provisioned one EC2 instance using Terraform.
- Installed Python, Flask, Node.js and Express using user-data.
- Deployed Flask on port 5000.
- Deployed Express on port 3000.
- Configured security groups.

### Part 2 – Separate EC2 Deployment

- Provisioned two EC2 instances.
- Deployed Flask on the backend instance.
- Deployed Express on the frontend instance.
- Configured networking and security groups using Terraform.

### Part 3 – Docker, ECR and ECS Deployment

- Created two ECR repositories.
- Built and pushed Docker images.
- Created an ECS cluster.
- Created Flask and Express ECS Fargate services.
- Configured an Application Load Balancer.
- Configured routing to the backend and frontend.

## Technologies Used

- Terraform
- AWS EC2
- AWS VPC
- AWS ECR
- AWS ECS Fargate
- AWS Application Load Balancer
- AWS S3
- Docker
- Python Flask
- Node.js Express

## Project Structure

```text
Terraform_Shivam/
├── backend/
├── frontend/
├── part1-single-ec2/
├── part2-separate-ec2/
├── part3-ecs-ecr/
├── screenshots/
├── documentation/
├── README.md
└── .gitignore
```

## Terraform Commands

Initialize:

```bash
terraform init
```

Validate:

```bash
terraform validate
```

Format:

```bash
terraform fmt -recursive
```

Generate plan:

```bash
terraform plan
```

Deploy:

```bash
terraform apply
```

View outputs:

```bash
terraform output
```

Destroy resources when no longer required:

```bash
terraform destroy
```

## Terraform State Management

Terraform remote state is configured using an Amazon S3 bucket with versioning and encryption enabled.

Separate state keys are maintained for all three deployment configurations.

## Docker and ECR

Docker images are built locally and pushed to the respective AWS ECR repositories.

## Screenshots

The screenshots folder contains deployment commands, Terraform outputs, EC2 instances, ECR repositories, ECS services and application verification evidence.

## GitHub Repository

Add your GitHub repository URL here:

[GitHub Repository](ADD_YOUR_GITHUB_REPOSITORY_URL)

## Conclusion

This project demonstrates infrastructure provisioning, configuration automation, containerization and deployment of Flask and Express applications on AWS using Terraform.