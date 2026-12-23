# Orders Service

A small Flask service with `GET /health` and `GET /orders`. 

## Quick start

Run the tests:

```bash
cd app
python3 -m venv .venv && . .venv/bin/activate
pip install -r requirements.txt -r requirements-dev.txt
pytest
```

Start the local Jenkins (first build takes a few minutes):

```bash
docker compose -f jenkins/docker-compose.yml up -d --build
```

Then open http://localhost:8080. This Jenkins is for local use only.

---

Replace everything below with your write-up.

## How to run and deploy
1.Run Terraform to create AWS infrastructure.

```bash
cd terraform
terraform init
terraform plan
terraform apply

```
2. Copy the EC2 instance ID from Terraform output and update the EC2_INSTANCE_ID  in Jenkinsfile variables.
3. Make the required application code changes.
4. Commit and push changes to the GitHub main branch using below commands.

```bash
cd Devops_test/
git add .
git commit -m "<Type your message here>"
git push -u origin main

```

5. Check the Jenkins CI/CD pipeline. It should automatically trigger through the GitHub webhook.

6. Monitor the pipeline stages:
   - Checkout
   - Lint and unit tests
   - Docker build
   - Push image to Amazon ECR
   - Deploy application to EC2 using SSM
7. Once the Jenkins pipeline turns green, access the deployed application using the EC2 public IP and application port provided in Terraform output.

## Decisions and trade-offs

## Issues found in the starter code

Issue	                               Where	                                     Why it matters	                         Fix
Application listening on 127.0.0.1 	app/main.py          Application accessible only inside the container, not externally.	Changed to 0.0.0.0.
Container running as root	        Dockerfile	         Gives the application unnecessary administrative privileges.	Created non-root appuser.
Extra blank lines (E303)	        app/main.py	             Violates formatting standards and fails Flake8             	Removed extra blank line.
AWS credentials hardcoded        	Jenkinsfile	              Exposes sensitive credentials in source code.	                Stored credentials in Jenkins Credentials Store and used withCredentials.

## SLI and SLO

## Estimated monthly cost if left running

## What I would improve with more time

## AI prompts used
