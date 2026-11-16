Confirmed that the Fider source code run before implementing Terraform IaC (infrastructure as code):

To run the application before containerising it and launching it using Terraform and GitHub Actions, the app runs natively from the terminal besides the database which is launched using docker compose.

docker compose up -d spins up two helper services in containers:

- Postgres (the database)
- MailHog (a fake email server, since Fider needs to send emails for signup/notifications)

To figure out how to run the application, I looked at the Makefile and CONTRIBUTING.md files which gave some detailed instructions.

---

## Reqirement 1: Application runs locally

- The CONTRIBUTING.md gave 2 ways to get the app running `make watch` or `make build` and `make run`.
- I tried the easier way first which was `make watch` but there were issues:

    - `watch-server` in `make watch` has a prerequisite `migrate` (assumes the fider binary exists but it doesn't).
    - `make watch` **doesn't** compile the fider binary (`build-server` missing) **nor** `build-ssr`.  

Figure 1: `make watch` which shows the migrate prerequisite
![alt text](<images/Screenshot (31).png>)



Figure 2: commands which ran Fider (make build and its prerequisites, run etc.). 
- also shows that migrate assumed Fider binary worked. 
![alt text](<images/Screenshot (29).png>)



## Requirement 2: Healthcheck Route Healthy

- In `fider/app/cmd/routes.go`, there was a health endpoint: "/_health"
- When I visited it, it returned `{"status":"Healthy"}` confirming that the app was healthy. 

![alt text](<images/Screenshot (32).png>)

## Containerising the app 

I plan to go with a multi-stage build as they create smaller images (they don't include build tools, compilers, or caches) and are faster to push/pull/deploy.

Golang has garbage collection as a compiled language which interpreted languages (e.g. Python, Ruby) don't offer so it should be useful at reducing the image size. I aim to compare the image size from building as a single-stage build to a multi-stage build.

Dockerfile:

- Visited docker hub and found the Golang image, and used alpine since it's small.
- Also visited the alpine image and believed that I should use it as the image in the final stage.  
- Alpine is < 5 MB so its really efficient.

Initially I was gonna use golang:1.27.1-alpine3.24 but in go.mod, it uses go 1.25.0.

https://www.skool.com/coderco/ecs-project-ask-debug-here?p=0f7ed696

Some things I learnt whilst putting the Dockerfile together:

It's completely normal for multi-stage docker builds to have heavy build stages.

I made sure to select small but funcitonal images, instead of running go or node which was massive, I landed on bookworm/bookworm-slim for my Golang and Node build stages which helped reduce the size of my image after it was built. 

When attempting to run my image, I ran into a few errors. One error was that `make` seemed not to be recognised. To install make I had to use APT since the `Bookworm` tag uses debian. Additionally, the docker build environment is automatically in root so sudo was not required.


## DOCKER COMPOSE HEALTHCHECK

I ran into an error when trying to run my image:

```
failed to get last migration record (app/pkg/dbx/migrate.go:57)
pq: the database system is starting up (57P03)
```

Fider attempted to connect while Postgres was still in the startup phase, fider attempted to fetch the migrations but postgres was not ready to accept hence the error.

The fix was adding a healthcheck in my docker-compose.yml file which confirmed that Postgres was healthy before Fider could begin migrating.

In my db healtheck in the docker-compose.yml file, 

I added `retries: 5` to allow Fider to 'knock on the door' (allow the healthcheck to fail 5 consecutive times, giving the db ample time to begin accepting connections). 

However, a better solution was to add a condition of the db being healthy (ready). This lets Fider wait until Postgres passes the healtcheck:

`condition: service_healthy`

References: 
1) https://github.com/peter-evans/docker-compose-healthcheck
2) https://stackoverflow.com/questions/65115627/safe-ways-to-specify-postgres-parameters-for-healthchecks-in-docker-compose
3) [PostgreSQL documentation on pg_isready command](https://www.postgresql.org/docs/9.4/app-pg-isready.html)
4) [docker compose db healthcheck conditions](https://oneuptime.com/blog/post/2026-01-25-docker-compose-depends-on/view)


## CONTAINER RUNNNG

![alt text](<images/Screenshot (41).png>)


The images were adjusted iteratively. 

The following image shows multiple versions of fider images: 

The latest is fider_image5.

![alt text](<images/Screenshot (42).png>)

## UPLOADING THE IMAGE TO ECR

The latest image has been pushed to Amazon ECR (Elastic Container Registry).
The reasons why I am uploading the image to ECR is so that my AWS services have a secure place to pull from to get te application running (and also to free up local disk space).

## CREATED THE REPOSITORY IN AWS ECR

- I made the ECR repo private so that it can be accessed using IAM policies/roles.
- A public repo would make the image public meaning anyone could download the image which I don't want for privacy.

![alt text](<images/Screenshot (43).png>)

Installed the AWS CLI so I could upload the image to ECR via the terminal (before CI/CD is introduced). 

![alt text](<images/Screenshot (44).png>)

Pushed the image, and made sure that my AWS credentials were linked to the CLI using `aws configure`.

[This is the reason](https://stackoverflow.com/questions/77207485/why-are-there-extra-untagged-images-in-amazon-ecr-after-doing-docker-push) why 3 images were displayed in the repo.

# CI/CD

(More info in CI/CD column in GitHub projects)

I decided to add the IAM role ARN to GitHub secrets.

To save time, I ran: `terraform apply -target=module.github-oidc` 
and then: `terraform output github_actions_role_arn`

I copied the arn output as a repository secret on my GitHub repo, and I referenced that arn as secrets.AWS_ROLE_ARN in deploy.yml

Error 1: Credentials could not be loaded, please check your action inputs: Could not load credentials from any providers

In deploy.yml, before I did not set the id-token and contents permissions.

![alt text](<images/Screenshot (111).png>)

Solution:

permissions:
  id-token: write
  contents: read

Error 2: fider/app/pkg/env was being ignored by .gitignore. 

- I previously had added boilerplate in .gitignore. 
- The solution was to add a leading / to env in .gitignore to make it /env/, which would ignore the root env.