# <p align="center">AWS ECS Fargate Project using Fider application</p>

<p align="center">
  <img src="https://img.shields.io/badge/Compute-ECS%20Fargate-FF9900" />
  <img src="https://img.shields.io/badge/IaC-Terraform-7B42BC" />
  <img src="https://img.shields.io/badge/Containerisation-Docker-2496ED" />
  <img src="https://img.shields.io/badge/Registry-Amazon%20ECR-FF9900" />
  <img src="https://img.shields.io/badge/Database-RDS%20PostgreSQL-527FFF" />
  <img src="https://img.shields.io/badge/Networking-AWS%20VPC-FF9900" />
  <img src="https://img.shields.io/badge/Load%20Balancing-ALB-FF9900" />
  <img src="https://img.shields.io/badge/State-S3%20Remote%20Backend-569A31" />
  <img src="https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-2088FF" />
  <img src="https://img.shields.io/badge/Auth-GitHub%20OIDC-181717" />
  <img src="https://img.shields.io/badge/TLS-ACM%20HTTPS-2E8B57" />
  <img src="https://img.shields.io/badge/DNS-Cloudflare-F38020" />
  <img src="https://img.shields.io/badge/Email-Amazon%20SES-E7157B" />
</p>

<p align="center">End-to-end AWS deployment of Fider on ECS Fargate, provisioned with Terraform and deployed through GitHub Actions (OIDC, Trivy image scanning, SHA-tagged images). Runs across two Availability Zones behind an ALB with HTTPS.</p>

## Architecture Diagram

<img src="images/architecture diagram.png" alt="AWS architecture diagram showing the Fider application deployed on ECS Fargate" width="600">

<a id="toc"></a>
## Table of Contents

<a id="toc-po"></a>1. [Project Overview](#1-project-overview)

<a id="toc-ad"></a>
2. [Application Demo](#2-application-demo)

<a id="toc-ao"></a>
3. [Architecture Overview](#3-architecture-overview)

<a id="toc-setup"></a>
4. [Project Setup](#4-project-setup)

<a id="toc-cicd"></a>
5. [CI/CD Pipelines](#5-cicd-pipelines)

<a id="toc-security"></a>
6. [Security](#6-security)

<a id="toc-structure"></a>
7. [Project Structure](#7-project-structure)

<a id="toc-structure"></a>
8. [Future Improvements](#8-future-improvements)

<a id="toc-pipeline"></a>
9. [Pipeline Screenshots](#9-pipeline-screenshots)

## [1. Project Overview](#toc)

[Fider](https://www.fider.io/) is a collaborative open platform to collect, prioritize feedback and vote on features. The application source code originates from [getfider/fider](https://github.com/getfider/fider); the infrastructure, Terraform, Docker setup and CI/CD pipelines are my own work.

I chose this application because it requires persistent data storage, introducing the additional challenge of integrating a relational database into the deployment architecture.

The project was developed incrementally, starting with manual AWS provisioning (ClickOps), followed by Infrastructure as Code and finally CI/CD automation.

### 1a. Key Design Decisions

|  | Decision | Alternatives | Why | Trade-off |
|---|---|---|---|---|
| **Compute** | ECS Fargate | ECS on EC2, EKS | Avoids managing and patching EC2 instances. | Can be more expensive than EC2 for tasks running continuously |
| **Hosting** | Docker on AWS (ECS) | VM (EC2), PaaS (Elastic Beanstalk, Render) | Full control over VPC, IAM and ALB configuration. | More setup and operational effort than a PaaS. |
| **NAT** | 2 NAT Gateways | 1 NAT Gateway, VPC endpoints |  Tasks need outbound internet (Google OAuth token exchange); one NAT per AZ avoids a single point of failure. | Roughly doubles NAT Gateway costs. |
| **Database** | Single-AZ RDS | Multi-AZ RDS | Lower cost; AWS Free Tier doesn't offer Multi-AZ | Less availability; Multi-AZ is the production choice. |

### 1b. Costs Breakdown

> [!NOTE]
> This is a portfolio project, so the infrastructure is torn down between sessions (`destroy.yml`) to avoid idle AWS costs.

Approximate cost if left running 24/7 (eu-west-2, AWS Pricing Calculator):

| Component | Approx. monthly cost |
|---|---|
| NAT Gateways (x2, one per AZ) | $73 |
| RDS PostgreSQL (db.t3.micro, single-AZ) | $61 |
| Fargate (2 tasks, 0.5 vCPU / 1 GB) | $41 |
| Application Load Balancer | $20 |
| **Total** | **~$196 USD** |

*Assumes ~7 GB/month NAT data processing and low traffic.*

**Reducing cost:** use a single NAT Gateway outside production (saves ~$36/month), add VPC endpoints for ECR, S3 and CloudWatch Logs to cut NAT data charges, and run a single task in dev.

### 1c. Expected traffic and Availability

I expect relatively low traffic, primarily from occasional users accessing the application to explore its functionality.

The architecture uses an Application Load Balancer to distribute incoming requests across registered ECS tasks. The ECS service is configured with a desired count of two Fargate tasks and uses private subnets across two Availability Zones.

This improves application availability by allowing tasks to run across separate Availability Zones. The architecture has not been load-tested.

## [2. Application Demo](#toc)

### 2a. Local Application Demo

Fider Account Verification Page:

<img src="images/Screenshot (41).png" alt="no-reply email" width="700">

### 2b. Deployed Application Demo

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

## [4. Project Setup](#toc)

### 4a. Project Dependencies:

- An AWS account
- A domain managed through Cloudflare
- GitHub repository secrets for AWS configuration, Cloudflare API token, database credentials, SMTP and Google/GitHub OAuth client IDs and secrets.
- A verified SES identity for email
- Terraform
- Docker

### 4b. Application Health Checks

#### 1) Local Application Health Check:

- I verified the Fider application's health endpoint during local development.
- The endpoint was defined in `fider/app/cmd/routes.go` at `/_health`.

Health endpoint returning `{"status":"Healthy"}` confirming the app was healthy:

![alt text](<images/Screenshot (32).png>)

#### 2) Deployed Application Health Check:

- Target group periodically checks the health of the application.
- Both registered ECS tasks reported healthy target statuses, confirming that they are passing the configured ALB health checks.

Target group showing healthy targets (AWS console):

<img src="images/Screenshot (147).png" alt="target group health checks in aws console" width="700">

## [5. CI/CD Pipelines](#toc)

All 3 pipelines run using workflow_dispatch for easy deployment and cost control:

| Workflow | Purpose |
|---|---|
| `apply.yml` | Runs `terraform init`, `fmt`, `validate` and `plan`, then provisions the infrastructure (`apply`) |
| `build.yml` | Builds the Docker image, scans it with Trivy for vulnerabilities, pushes it to ECR tagged with the commit SHA and `latest`, and updates the ECS service so the new image rolls out |
| `destroy.yml` | Tears down the infrastructure |

### Running it:

1. Apply the bootstrap configuration locally to create the S3 backend and GitHub Actions OIDC resources.
2. Run `apply.yml` to provision the infrastructure.
3. Run `build.yml` to push the image and deploy it.

> [!IMPORTANT]
> Do not cancel a pipeline run while `terraform apply` or `terraform destroy` steps are running. It can leave resources untracked by the Terraform state and leave the state locked.

## [6. Security](#toc)

- **No long-lived AWS credentials:** GitHub Actions assumes an IAM role via OIDC.
- **Non-root container:** the application runs as a dedicated non-root user.
- **Private networking:** ECS tasks and RDS are in private subnets and not publicly accessible. The ALB is the only public entry point.
- **HTTPS:** TLS terminates at the ALB with an ACM certificate.
- **Image scanning:** Build pipeline scanned with Trivy, it fails when high or critical vulnerabilities are found.

## [7. Project Structure](#toc)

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

## [8. Future Improvements](#toc)

- **Move the ECR repository into `bootstrap/`:** `apply.yml` currently creates the ECR repository, so ECS tasks start before an image exists and `build.yml` can only run afterwards. Creating the repository in the bootstrap configuration would let the image be built and pushed before `apply.yml` runs, and would keep images when I run `destroy.yml`.
- **Least-privilege IAM:** tighten the permissions on the GitHub Actions role and the ECS task roles to only the actions they need.
- **PR-triggered checks:** run `terraform fmt`, `validate` and `plan` on pull requests, with `apply` only on merge.
- **Multi-AZ RDS:** remove the database as a single point of failure.
- **VPC endpoints:** add endpoints for ECR, S3 and CloudWatch Logs to cut NAT data charges.

## [9. Pipeline Screenshots](#toc)

Screenshots of the pipelines running successfully.

Docker image build pipeline (build.yml):

<img src="images/Screenshot (144).png" alt="alt text" width="1000">

Build terraform infrastructure (apply.yml):

<img src="images/Screenshot (132).png" alt="alt text" width="1000">

Destroy terraform infrastructure (destroy.yml):

<img src="images/Screenshot (133).png" alt="alt text" width="1000">