# Orders Service

A small Flask service with `GET /health` and `GET /orders`. 

## Quick start

#Run App Locally 

```bash
cd app
python3 -m venv .venv  &&. .venv/bin/activate 
pip install -r requirements.txt -r requirements-dev.txt
pytest
python main.py 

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
   - Tests
   - Docker build
   - Push image to Amazon ECR
   - Deploy application to EC2 using SSM
7. Once the Jenkins pipeline turns green, access the deployed application using the EC2 public IP and application port provided in Terraform output.
 Example :
 ```bash
  http://<ec2-public-ip>:5000/health
  http://<ec2-public-ip>:5000/orders
```

## Decisions and trade-offs

## Key Decisions and Trade-offs

| Decision | Trade-off |
|---|---|
| Docker for application deployment | Requires Docker installation and additional resources. |
| Terraform for infrastructure provisioning |  Requires Terraform state management. |
| AWS SSM instead of SSH | Requires SSM Agent, IAM permissions and connectivity. |
| CloudWatch and SNS | Notifications may have evaluation and delivery delays. |

## Issues found in the starter code

| Issue | Where | Why it matters | Fix |
|---|---|---|---|
| Application listening on `127.0.0.1` | `app/main.py` | Application accessible only inside the container, not externally. | Changed to `0.0.0.0`. |
| Container running as root | `Dockerfile` | Gives the application unnecessary administrative privileges. | Created non-root `appuser`. |
| Extra blank lines (E303) | `app/main.py` | Violates formatting standards and fails Flake8. | Removed extra blank line. |
| AWS credentials hardcoded | `Jenkinsfile` | Exposes sensitive credentials in source code. | Stored credentials in Jenkins Credentials Store and used `withCredentials`. |

## SLI and SLO

## Estimated monthly cost if left running

EC2 Instance:
1 instances x 0.0104 USD On Demand hourly cost x 730 hours in a month = 7.592000 USD
On-Demand instances (monthly): 7.592000 USD

Cloudwatch:

Metrics:

Tiered price for: 1 metrics
1 metrics x 0.30 USD = 0.30 USD
Total tier cost = 0.30 USD (Metrics cost (includes custom metrics))
CloudWatch Metrics cost (monthly): 0.30 USD

Logs:

1 GB x 0.50 USD = 0.50 USD
Standard Logs Data Ingested cost: 0.50 USD
1.00 GB per month x 0.15 Storage compression factor x 1 Logs retention factor x 0.03 USD = 0.0045 USD
0.50 USD + 0.0045 USD = 0.5045 USD
CloudWatch Logs Ingested and Storage cost (monthly): 0.50 USD

Alarm:

1 alarm metrics x 0.10 USD = 0.10 USD (Standard Resolution Alarms cost)
CloudWatch  Alarms cost (monthly): 0.10 USD

SNS:

Tiered price for: 100 calls
100 calls x 0.00 USD = 0.00 USD
Total tier cost = 0.00 USD (EMAIL/EMAIL-JSON Notifications cost)
SNS Requests and Notifications cost (monthly): 0.00 USD

IAM:
AWS IAM is free

Total AWS Monthly cost : 7.592000 USD +  (0.30 USD + 0.50 USD + 0.10 USD ) +  0.00 USD = 8.492 USD


## What I would improve with more time

 with time i would improve following things
 - seperate cicd for application deployment and terraform infrastructure deployment
 - Use kubernetes services for application deployment like EKS
 - use docker image vulnerability scanning tool like trivy
 - Use private VPC network

## AI prompts used

Used AI for 
- commands correction, 
- script correction 
- some part of terraform code generation.
- documentation