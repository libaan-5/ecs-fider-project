# AWS ECS Fargate Project using Fider application

## Description

I deployed Fider on ECS Fargate. 

**I decided to go with Fargate since most of the server-side stuff is abstracted.**

I chose this application since it requires a database and I wanted to challenge myself and deploy it regardless of that constraint.

# Why did I host it on ECS? - Why not a normal VM or a free deploy like Vercel or Netlify ?

- I chose ECS Fargate over VM’s free-deploy platforms because they abstract away most of the AWS components I wanted to implement in this project. 
- Additionally, VM’s are not light-weight like docker containers as they contain a seperate guest OS, pushing docker containers to AWS ECR is faster and more efficient as they’re lighter as they use the host OS.
- **Finally, they dont provide me with the same scaling flexibility that AWS Auto Scaling Groups do.**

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



