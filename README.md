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