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