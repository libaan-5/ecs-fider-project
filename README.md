# AWS ECS Fargate Project using Fider application

### Table of Contents

1. Project Overview
2. Application Demo
3. Architecture Diagram
4. Project Setup
5. Development Process
6. Project Structure
7. Pipeline Screenshots

## 1. Project Overview

Fider is a collaborative open platform to collect, prioritize feedback and vote on features.

I chose this application because it requires persistent data storage, introducing the additional challenge of integrating a relational database into the deployment architecture.

The infrastructure is provisioned using Terraform, while GitHub Actions is used to automate infrastructure provisioning and Docker image publishing. 

The project was developed incrementally, starting with manual AWS provisioning (ClickOps), followed by Infrastructure as Code and finally CI/CD automation.

### 1a. Why ECS Fargate over ECS EC2?

I chose AWS Fargate because I wanted to focus on deploying and managing containerised applications without having to provision, patch or maintain the underlying EC2 instances.

With Fargate, AWS manages the underlying compute infrastructure, allowing me to define the CPU and memory requirements for my ECS tasks while focusing on the application and its deployment.

### 1b. Why use Fargate? Why not a Virtual Machine or a Platform-as-a-Service?

My aim was to gain practical experience configuring cloud infrastructure rather than relying on a platform that abstracts most of the underlying infrastructure.

Using AWS allowed me to work with services such as VPC, IAM, ECS, ECR, RDS and Application Load Balancers.

I also wanted to containerise the application using Docker. Containers package an application and its dependencies into a consistent image that can be deployed across different environments.

Unlike traditional virtual machines, containers generally share the host operating system's kernel rather than running a separate guest operating system. This typically makes containers more lightweight in terms of resource overhead.

### 1c. Expected traffic

This is a portfolio project intended for demonstration purposes rather than a production application.

I expect relatively low traffic, primarily from occasional users accessing the application to explore its functionality.

The architecture uses an Application Load Balancer to distribute incoming requests across registered ECS tasks. The ECS service is configured with a desired count of two Fargate tasks and uses private subnets across two Availability Zones.

This improves application availability by allowing tasks to run across separate Availability Zones. However, the architecture has not been load-tested, and the RDS database remains a Single-AZ deployment. 

## 2. Application Demo

Creating a new Fider account:

https://github.com/user-attachments/assets/ca0aee64-f7c2-4b8e-8ee6-2d1a938911e3

Fider account verification email delivered through Amazon SES:

<img src="images/Screenshot (136).png" alt="Fider account verification email sent through Amazon SES" width="500">

Testing Fider application functionality and Google OAuth 2.0 sign-in:

https://github.com/user-attachments/assets/61ab4f46-c63c-4d96-a072-9d7d405c8041

Fider notification email sent from the configured no-reply address:

<img src="images/Screenshot (134).png" alt="Fider email notification received from the configured no-reply address" width="600">

<img src="images/Screenshot (135).png" alt="no-reply email" width="400">

## 3. Architecture Diagram

<img src="images/architecture diagram.png" alt="AWS architecture diagram showing the Fider application deployed on ECS Fargate" width="700">

- One VPC containing two public and two private subnets.
- Subnets distributed across two Availability Zones (eu-west-2a and eu-west-2b).
- Two NAT Gateways, with one deployed in each public subnet.
- One ECS cluster running a Fargate service configured with two desired tasks across the private subnets.
- One internet-facing Application Load Balancer deployed across the public subnets.
- One private RDS PostgreSQL instance.
- Amazon ECR for storing Docker images.
- Amazon S3 for remote Terraform state storage, with state locking enabled.
- GitHub Actions authenticating with AWS through OpenID Connect (OIDC).
- IAM roles and policies defining permissions for GitHub Actions and ECS.
- Amazon SES for application email delivery.

The RDS instance uses a Single-AZ deployment. When initially configuring the database, I selected the AWS Free Tier template, which made the Multi-AZ deployment options unavailable in the console.

A Multi-AZ deployment would provide a standby database instance in another Availability Zone, improving database availability. This is an improvement I would consider for a production environment.

## 4. Project Setup

I signed in at aws.amazon.com, created an IAM user and gave it permissions.

I pushed the docker image 

### 4a. Local Setup

### 4b. Pipeline Setup

Steps I took to run the Fider app using GitHub Actions:

1. Deploy the bootstrap configuration on AWS:

```
cd bootstrap

terraform apply
```

2. After the bootstrap config is up, run the GitHub Actions 'apply' pipeline which will provision the Fider applications infrastructure.

3. After, run the the GitHub Actions 'deploy' pipeline, to push the Docker image to AWS ECR.

[IMPORTANT] Do not cancel a pipeline run while `terraform apply` or `terraform destroy` is running. It can leave AWS resources untracked by the Terraform state and leave the state locked.

4. Visited the domain `app.libaanolow.co.uk` (currently not up to avoid incurring costs).

### 4c. Project Dependencies

* AWS account
* Domain (I used a domain from Cloudflare)

## 5. Development Process

To create the project, I employed an agile development process where I made small iterative changes as commits.

### 5a. Earliest Version (ClickOps)

My earliest version of the project involved me provisioning the infrastructure manually through the AWS Console. I did this so I could understand how all of the services and components connected together before I rebuilt it with Terraform and GitHub Actions in later versions.

### 5b. Later version (IaC)

The main change was adding Terraform, and running Terraform plan, apply, and destroy commands locally in the terminal. This made it significantly easier for me to provision and tear down infrastructure.

I made sure to make small commits so that I could fallback to versions of the code which were good, which increased readability and kept commit history clean (didnt need to read huge commits if I had to revert or troubleshoot mistakes).

### 5c. Final version (IaC + CI/CD)

Instead of provisioning the infrastructure through my console, I implemented 3 pipelines:

- deploy.yml pushed my docker image to ECR.
- apply.yml provisioned the infrastructure.
- destroy.yml destroyed my infrastructure.

I would use workflow_dispatch to simply press a button in my GitHub Actions repo and run each individual pipeline.  

## 6. Project Structure

```
ecs-project/
├── .github/
│   └── workflows
│       ├── apply.yml
│       ├── deploy.yml
│       └── destroy.yml
├── bootstrap/
│   ├── bucket.tf
│   ├── main.tf
│   ├── outputs.tf
├── fider/
│   ├── app/
│   ├── dist/
│   └─ ...
├── images/
│   └─ Screenshot(...).png
├── infrastructure/
│   ├── modules/
│   │   ├── acm/
│   │   ├── cert_validation/
│   │   ├── cloudflare/
│   │   ├── ecr/
│   │   ├── ecs/
│   │   ├── rds/
│   │   ├── ses/
│   │   └── vpc/
│   ├── backend.tf
│   ├── main.tf
│   ├── outputs.tf
│   ├── provider.tf
│   └── variables.tf
├── .dockerignore
├── .gitignore
├── Dockerfile
└── README.md
```

## 7. Pipeline Screenshots

Screenshots of the pipelines running successfully.

Docker image build pipeline (deploy.yml):

<img src="images/Screenshot (131).png" alt="alt text" width="1000">

Build terraform infrastructure (apply.yml):

<img src="images/Screenshot (132).png" alt="alt text" width="1000">

Destroy terraform infrastructure (destroy.yml):

<img src="images/Screenshot (133).png" alt="alt text" width="1000">