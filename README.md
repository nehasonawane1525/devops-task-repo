# Orders Service

A small Flask service with `GET /health` and `GET /orders`. See the assessment brief for your tasks.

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
