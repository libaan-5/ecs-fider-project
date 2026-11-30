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

I decided to go with Fargate since I wanted to avoid the additional complexity of managing servers and focus on deploying and running my application.

I chose AWS Fargate because I wanted to focus on container orchestration and deployment without having deal with the additional complexity of managing servers (EC2).

Fargate abstracts away all of the infrastructure management, allowing me to focus on the application infrastructure, including networking, security groups and IAM permissions.

### 1b. Why not a normal VM or a free deploy like Vercel or Netlify ?

In this project, my aim was to directly configure cloud infrastructure rather than use VM’s / free-deploys which abstract that. Using AWS allowed me to create a VPC and use services such as IAM, ECS, ECR, RDS and Application Load Balancers. 

I also wanted to containerise the application using Docker so that the application and its dependencies could be packaged into a consistent image and deployed through different environments. VM’s are not light-weight like docker containers as they contain a seperate guest OS, pushing containers to container registries (like AWS ECR / Dockerhub) is faster and more efficient since they use the host OS.

### 1c. Expected traffic

This is a portfolio project intended for demonstration purposes, rather than a production application.

I expect relatively low traffic, likely consisting of occasional users accessing the application to explore its functionality.

The architecture uses an Application Load Balancer to distribute incoming requests to registered ECS targets. Two tasks run across two AZs for availability, **however the current deployment is not yet load-tested for high traffic volumes.**

## 2. Application Demo

Clips of the app being ran.
HTTPS visible in the browser.

## 3. Architecture Diagram

![alt text](<images/Screenshot (117).png>)

- 2 Public Subnets
- 2 Private Subnets
- 2 availability-zones (considering high-availability)
- 2 NAT Gateway's (1 per public subnet)
- ECS cluster per availability-zone
- S3 bucket (to store Terraform statefile remotely with state locking enabled)
- IAM Roles considering least-privilege
- OIDC

Limited through AWS free tier: 

I was unable to place a standby RDS instance in the other availability zone.

## 4. Project Setup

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

The first version of the project was Created everything on AWS console, main reason why I did this is so I could understand how all of the services and components connected together before I rebuilt it with terraform + github actions later.

### 5b. Later version (IaC)

The main change was adding Terraform, and running terraform plan, apply, and destroy in the terminal. This made it significantly easier for me to provision and tear down infrastructure.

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
│   │   ├── github-oidc/
│   │   ├── rds/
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

![alt text](<images/Screenshot (131).png>)

Build terraform infrastructure (apply.yml):

![alt text](<images/Screenshot (132).png>)

Destroy terraform infrastructure (destroy.yml):

![alt text](<images/Screenshot (133).png>)