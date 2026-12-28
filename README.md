# Zero-Downtime Container Deployment Pipeline on AWS with GitHub Actions

![AWS](https://img.shields.io/badge/Cloud-AWS-orange)
![Docker](https://img.shields.io/badge/Container-Docker-blue)
![CI/CD](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-black)
![Deployment](https://img.shields.io/badge/Strategy-Blue--Green-green)
![Python](https://img.shields.io/badge/Language-Python-blue)

## Project Overview

The **Zero-Downtime Container Deployment Pipeline** is a DevOps project designed to automate application deployment using AWS EC2, Docker, Nginx, and GitHub Actions.

The project uses a Blue-Green Deployment strategy to minimize application downtime during updates.

A new Docker container is started alongside the existing application. After the new container passes its health check, Nginx switches incoming traffic to the new version.

## Objectives

- Automate application deployment using GitHub Actions.
- Build and package applications using Docker.
- Store Docker images in Docker Hub.
- Deploy containers on AWS EC2.
- Implement Blue-Green Deployment.
- Use health checks before switching traffic.
- Minimize service interruption during application updates.

## Architecture

**Deployment workflow:**

Developer → GitHub → GitHub Actions → Docker Build → Docker Hub → AWS EC2 → Docker Containers → Nginx → Users

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Hosts the application |
| Ubuntu Linux | Server operating system |
| Git and GitHub | Source code management |
| GitHub Actions | CI/CD automation |
| Docker | Application containerization |
| Docker Hub | Docker image registry |
| Python Flask | Web application |
| Gunicorn | Python application server |
| Nginx | Reverse proxy and traffic switching |
| Bash | Deployment automation |

## Project Directory Structure

```text
zero-downtime-deployment/
│
├── .github/
│   └── workflows/
│       └── deploy.yml
│
├── app/
│   ├── app.py
│   └── requirements.txt
│
├── nginx/
│   └── nginx.conf
│
├── scripts/
│   └── deploy.sh
│
├── Dockerfile
├── .dockerignore
├── .gitignore
└── README.md
```

## How the Project Works

1. Developer pushes application code to GitHub.
2. GitHub Actions starts the CI/CD workflow.
3. The application Docker image is built.
4. The image is pushed to Docker Hub.
5. The deployment workflow connects to AWS EC2.
6. A new container starts on the inactive application port.
7. The deployment script checks the application's health endpoint.
8. Nginx switches traffic to the new healthy container.
9. The previous container is stopped after the traffic switch.

## Blue-Green Deployment Strategy

The project uses two application ports:

| Environment | Port | Purpose |
|---|---:|---|
| Blue | 5001 | First application environment |
| Green | 5002 | Second application environment |

The active environment serves user requests while the new version starts in the inactive environment.

After a successful health check, Nginx switches traffic to the new environment.

The environments exchange roles during subsequent deployments.

## Application Health Check

The Flask application provides a health endpoint:

```text
/health
```

Test locally on the EC2 server:

```bash
curl http://localhost:5000/health
```

Expected response:

```json
{
  "status": "healthy",
  "version": "v1"
}
```

## Installation and Setup

### 1. Update Ubuntu

```bash
sudo apt update
sudo apt upgrade -y
```

### 2. Install Docker

Install Docker Engine and Docker Compose plugin using the official Docker Ubuntu repository.

Verify:

```bash
docker --version
docker compose version
```

### 3. Clone the repository

```bash
git clone https://github.com/Aditya-8899/zero-downtime-deployment.git

cd zero-downtime-deployment
```

### 4. Build the Docker image

```bash
docker build -t zero-downtime-app:v1 .
```

### 5. Run the application

```bash
docker run -d \
  --name zero-app \
  -p 5000:5000 \
  -e APP_VERSION=v1 \
  zero-downtime-app:v1
```

### 6. Verify the application

```bash
docker ps
curl http://localhost:5000/health
```

## GitHub Actions Secrets

Configure the required secrets under:

**GitHub Repository → Settings → Secrets and variables → Actions**

| Secret | Purpose |
|---|---|
| DOCKERHUB_USERNAME | Docker Hub username |
| DOCKERHUB_TOKEN | Docker Hub access token |
| EC2_HOST | EC2 public IP address |
| EC2_SSH_KEY | Private SSH key for EC2 access |

Never upload private keys, access tokens, or passwords to GitHub.

## Advantages

- Reduces application downtime during deployment.
- Automates deployment tasks.
- Provides consistent application packaging through Docker.
- Supports health checks before traffic switching.
- Helps developers release application updates more frequently.
- Improves understanding of real-world CI/CD workflows.

## Limitations

- Requires additional resources while both containers run.
- A single EC2 instance remains a single point of failure.
- Nginx and deployment scripts require correct configuration.
- Database migrations need separate planning.
- AWS infrastructure and Docker image storage may incur costs.

## Future Improvements

- Add an AWS Application Load Balancer.
- Deploy across multiple EC2 instances.
- Integrate Amazon CloudWatch monitoring.
- Add automated rollback and deployment notifications.
- Use AWS Systems Manager or secure OIDC-based deployment authentication.
- Add automated application tests.

## Project Information

**Project Name:** Zero-Downtime Container Deployment Pipeline on AWS with GitHub Actions

**Category:** Cloud Computing and DevOps

**Developer:** Aditya Jadhav

**GitHub:** https://github.com/Aditya-8899

**Repository:** https://github.com/Aditya-8899/zero-downtime-deployment

---

If you found this project useful, please give the repository a ⭐.

![Application Workflow](https://github.com/Aditya-8899/zero-downtime-deployment/blob/main/Screenshot%202026-12-28%20234529.png?raw=true)

![Application Homepage](https://github.com/Aditya-8899/zero-downtime-deployment/blob/main/image.png?raw=true)


