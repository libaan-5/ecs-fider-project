# AWS ECS Fargate Project using Fider application

## What is Fider?

Fider is a 

I chose Fider as my application because it requires a database and I wanted to challenge myself and deploy it regardless of that constraint.

## Why ECS Fargate over ECS EC2?

I decided to go with Fargate since I wanted to avoid the additional complexity of managing servers and focus on deploying and running my application.

# Why not a normal VM or a free deploy like Vercel or Netlify ?

- VM’s / free-deploy platforms abstract away most of the AWS components I wanted to implement in this project. 
- Additionally, VM’s are not light-weight like docker containers as they contain a seperate guest OS, pushing docker containers to AWS ECR is faster and more efficient as they’re lighter as they use the host OS.
- **Finally, they dont provide me with the same scaling flexibility that AWS Auto Scaling Groups do.**

## How many users / how many do I expect?

This is a demo portfolio project, expected to serve single digit users but its built to handle large amounts of traffic via the ALB. 

## How I ran it

1. Deploy the bootstrap configuration on AWS:

`cd bootsrap
terraform apply`

2. After the bootstrap config is up, run the GitHub Actions 'deploy' pipeline to push the Docker image to AWS ECR.

3. After, run the the GitHub Actions 'apply' pipeline, which will provision the Fider applications infrastructure.

[IMPORTANT] Do not cancel a pipeline run while `terraform apply` or `terraform destroy` is running. It can leave AWS resources untracked by the Terraform state and leave the state locked.

4. Visited the domain `app.libaanolow.co.uk` (currently not up to avoid incurring costs).

### Dependencies

* AWS account
* Domain (I used a domain from Cloudflare)

### Architecture Diagram

![alt text](<images/Screenshot (117).png>)

- 2 Public Subnets
- 2 Private Subnets

- 2 availability-zones (considering high-availability)
- ECS cluster per availability-zone.  

- Terraform remote state in S3 with state locking

- IAM Roles considering least-privilege
- OIDC

Limited through AWS free tier: 

I was unable to place a standby RDS instance in the other availability zone.


## Development Process

To create the project, I employed an agile development process where I made small iterative changes as commits.

1. Earliest Version (ClickOps)

The first version of the project was Created everything on AWS console, main reason why I did this is so I could understand how all of the services and components connected together before I rebuilt it with terraform + github actions later.

2. Later version (IaC)

I made sure to make small commits so that I could fallback to versions of the code which were good, which increased readability and kept commit history clean (didnt need to read huge commits if I had to revert or troubleshoot mistakes).

3. Final version (CI/CD)

I didn't tear this version down like I however instead of running provisioning the infrastructure through my console, I implemented 3 pipelines:

a. deploy.yml pushed my docker image to ECR.
b. apply.yml provisioned the infrastructure.
c. destroy.yml destroyed my infrastructure.

## Repository Structure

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
│   ├── terraform.tfvars
│   └── variables.tf
├── .dockerignore
├── .gitignore
├── Dockerfile
└── README.md
```

## Screenshots

Screenshots of the app running successfully.