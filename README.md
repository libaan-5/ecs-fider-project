# AWS ECS Fargate Project using Fider application

![Compute](https://img.shields.io/badge/Compute-ECS%20Fargate-FF9900)
![IaC](https://img.shields.io/badge/IaC-Terraform-7B42BC)
![Containerisation](https://img.shields.io/badge/Containerisation-Docker-2496ED)
![Registry](https://img.shields.io/badge/Registry-Amazon%20ECR-FF9900)
![Database](https://img.shields.io/badge/Database-RDS%20PostgreSQL-527FFF)
![Networking](https://img.shields.io/badge/Networking-AWS%20VPC-FF9900)
![Load Balancing](https://img.shields.io/badge/Load%20Balancing-ALB-FF9900)
![State](https://img.shields.io/badge/State-S3%20Remote%20Backend-569A31)
![CI/CD](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF)
![Auth](https://img.shields.io/badge/Auth-GitHub%20OIDC-181717)
![TLS](https://img.shields.io/badge/TLS-ACM%20HTTPS-2E8B57)
![DNS](https://img.shields.io/badge/DNS-Cloudflare-F38020)
![Email](https://img.shields.io/badge/Email-Amazon%20SES-E7157B)

<img src="images/architecture diagram.png" alt="AWS architecture diagram showing the Fider application deployed on ECS Fargate" width="700">

<a id="toc"></a>
### Table of Contents

<a id="toc-po"></a>1. [Project Overview](#1-project-overview)

<a id="toc-ad"></a>
2. [Application Demo](#2-application-demo)

<a id="toc-ao"></a>
3. [Architecture Overview](#3-architecture-overview)

<a id="toc-setup"></a>
4. [Project Setup](#4-project-setup)

<a id="toc-dp"></a>
5. [Development Process](#5-development-process)

<a id="toc-structure"></a>
6. [Project Structure](#6-project-structure)

<a id="toc-pipeline"></a>
7. [Pipeline Screenshots](#7-pipeline-screenshots)


<a id="project-overview"></a>
## [1. Project Overview](#toc)

Fider is a collaborative open platform to collect, prioritize feedback and vote on features.

I chose this application because it requires persistent data storage, introducing the additional challenge of integrating a relational database into the deployment architecture.

The infrastructure is provisioned using Terraform, while GitHub Actions is used to automate infrastructure provisioning and Docker image publishing. 

The project was developed incrementally, starting with manual AWS provisioning (ClickOps), followed by Infrastructure as Code and finally CI/CD automation.

### 1a. Why ECS Fargate over ECS EC2?

I chose AWS Fargate because I wanted to focus on deploying and managing containerised applications without having to provision, patch or maintain the underlying EC2 instances.

With Fargate, AWS manages the underlying compute infrastructure, allowing me to define the CPU and memory requirements for my ECS tasks while focusing on the application and its deployment.

### 1b. Why not a Virtual Machine or a Platform-as-a-Service?

My aim was to gain practical experience configuring cloud infrastructure rather than relying on a platform that abstracts most of the underlying infrastructure.

Using AWS allowed me to work with services such as VPC, IAM, ECS, ECR, RDS and Application Load Balancers.

I also wanted to containerise the application using Docker. Containers package an application and its dependencies into a consistent image that can be deployed across different environments.

Unlike traditional virtual machines, containers generally share the host operating system's kernel rather than running a separate guest operating system. This typically makes containers more lightweight in terms of resource overhead.

### 1c. Expected traffic and Availability

> [!NOTE]
> This is a portfolio project intended for demonstration purposes rather than a production application. Therefore, the application is currently not running to avoid unnecessary AWS costs. 

I expect relatively low traffic, primarily from occasional users accessing the application to explore its functionality.

The architecture uses an Application Load Balancer to distribute incoming requests across registered ECS tasks. The ECS service is configured with a desired count of two Fargate tasks and uses private subnets across two Availability Zones.

This improves application availability by allowing tasks to run across separate Availability Zones. However, the architecture has not been load-tested, and the RDS database remains a Single-AZ deployment. 

## [2. Application Demo](#toc)

Creating a new Fider account:

https://github.com/user-attachments/assets/ca0aee64-f7c2-4b8e-8ee6-2d1a938911e3

Fider account verification email delivered through Amazon SES:

<img src="images/Screenshot (136).png" alt="Fider account verification email sent through Amazon SES" width="500">

Testing Fider application functionality and Google OAuth 2.0 sign-in:

https://github.com/user-attachments/assets/61ab4f46-c63c-4d96-a072-9d7d405c8041

Fider notification email sent from the configured no-reply address:

<img src="images/Screenshot (134).png" alt="Fider email notification received from the configured no-reply address" width="600">

<img src="images/Screenshot (135).png" alt="Demonstrating the no-reply email belongs to me" width="400">

## [3. Architecture Overview](#toc)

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

## [4. Project Setup](#toc)

The project uses Terraform to provision the AWS infrastructure and GitHub Actions to automate infrastructure provisioning, destruction and Docker image publishing.

#### 4a. Project Dependencies:

- An AWS account
- A domain managed through Cloudflare
- GitHub repository secrets for AWS configuration, database credentials, SMTP and OAuth integrations.
- Terraform
- Docker
- GitHub Actions

### 4b. Local Application Testing

- I verified the Fider application's health endpoint during local development.
- The endpoint was defined in `fider/app/cmd/routes.go` at `/_health`.
- When I visited it, it returned `{"status":"Healthy"}` confirming that the app was healthy. 

![alt text](<images/Screenshot (32).png>)

Fider Account Verification Page (Local Deployment):

<img src="images/Screenshot (41).png" alt="no-reply email" width="700">

### 4c. Pipeline Setup

Steps I took to run the Fider app using GitHub Actions:

1. Apply the bootstrap configuration separately to create the S3 backend and GitHub Actions OIDC resources.

```
cd bootstrap

terraform apply
```

2. After the bootstrap config is up, run the GitHub Actions 'apply.yml' pipeline which will provision the Fider applications infrastructure.

3. After, run the GitHub Actions 'build.yml' pipeline, to build and push the Docker image to AWS ECR using both the Git commit SHA and `latest` tags.

> [!IMPORTANT]
> Do not cancel a pipeline run while `terraform apply` or `terraform destroy` steps are running. It can leave AWS resources untracked by the Terraform state and leave the state locked.

## [5. Development Process](#toc)

To create the project, I employed an agile development process where I made small iterative changes as commits.

### 5a. Earliest Version (ClickOps)

I initially provisioned the AWS infrastructure manually through the AWS Console.

This helped me understand how the different AWS services interacted before rebuilding the architecture using Terraform and GitHub Actions.

### 5b. Later version (IaC)

I introduced Terraform to define and provision the AWS infrastructure as code.

I used `terraform plan`, `terraform apply` and `terraform destroy` to review changes, provision resources and tear down the infrastructure.

I also made incremental Git commits to keep changes manageable, making it easier to review previous implementations and to revert changes when necessary.

### 5c. Final version (IaC + CI/CD)

In the final version, I integrated Terraform with GitHub Actions to automate infrastructure management and Docker image pushing.

- build.yml pushed my docker image to ECR.
- apply.yml provisioned the infrastructure.
- destroy.yml destroyed my infrastructure.

I would use workflow_dispatch so that I could manually run each individual pipeline.

GitHub Actions authenticates with AWS through OpenID Connect (OIDC), allowing workflows to assume an IAM role and obtain temporary AWS credentials without storing long-lived AWS access keys.

## [6. Project Structure](#toc)

```
ecs-fider-project/
├── .github/
│   └── workflows
│       ├── apply.yml
│       ├── build.yml
│       └── destroy.yml
│       
├── bootstrap/
│   ├── bucket.tf
│   ├── main.tf
│   └─  outputs.tf
│ 
├── fider/
│   ├── app/
│   ├── dist/
│   └─ ...
│ 
├── images/
│   ├── architecture diagram.png
│   └─ ...
│ 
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
│
├── .dockerignore
├── .gitignore
├── Dockerfile
└── README.md
```

<a id="toc-setup"></a>
## [7. Pipeline Screenshots](#toc)

Screenshots of the pipelines running successfully.

Docker image build pipeline (build.yml):

<img src="images/Screenshot (144).png" alt="alt text" width="1000">

Build terraform infrastructure (apply.yml):

<img src="images/Screenshot (132).png" alt="alt text" width="1000">

Destroy terraform infrastructure (destroy.yml):

<img src="images/Screenshot (133).png" alt="alt text" width="1000">