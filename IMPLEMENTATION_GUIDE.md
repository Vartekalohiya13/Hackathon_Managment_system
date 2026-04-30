# DEVOPS PROJECT IMPLEMENTATION GUIDE
# Hackathon Management System - Complete Walkthrough

## 🎯 HOW THIS PROJECT WORKS

### Architecture Overview

```
┌──────────────────────────────────────────────────────────────────┐
│                         DEVELOPER                                 │
│                     (Your Computer)                               │
└────────────────────┬─────────────────────────────────────────────┘
                     │
                     │ git push
                     ▼
┌──────────────────────────────────────────────────────────────────┐
│                      GIT REPOSITORY                               │
│                      (GitHub/GitLab)                              │
└────────────────────┬─────────────────────────────────────────────┘
                     │
                     │ webhook trigger
                     ▼
┌──────────────────────────────────────────────────────────────────┐
│                    JENKINS (CI/CD SERVER)                         │
├──────────────────────────────────────────────────────────────────┤
│  Stage 1: Checkout     → Get code from Git                       │
│  Stage 2: Build        → mvn compile                             │
│  Stage 3: Test         → mvn test                                │
│  Stage 4: Package      → mvn package (creates .jar)              │
│  Stage 5: Quality      → Code analysis                           │
│  Stage 6: Docker Build → docker build -t app:tag                 │
│  Stage 7: Push         → docker push to registry                 │
│  Stage 8: Deploy       → ansible-playbook deploy.yaml            │
│  Stage 9: Verify       → kubectl get pods                        │
│  Stage 10: Health      → curl health endpoint                    │
└────────────────────┬─────────────────────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────────────────────┐
│                     DOCKER REGISTRY                               │
│                   (Docker Hub/Private)                            │
│              Stores: app:v1, app:v2, app:latest                  │
└────────────────────┬─────────────────────────────────────────────┘
                     │
                     │ ansible pulls image
                     ▼
┌──────────────────────────────────────────────────────────────────┐
│                  KUBERNETES CLUSTER                               │
├──────────────────────────────────────────────────────────────────┤
│  ┌────────────┐  ┌────────────┐  ┌────────────┐                │
│  │   Pod 1    │  │   Pod 2    │  │   Pod 3    │                │
│  │ Container  │  │ Container  │  │ Container  │                │
│  │  Running   │  │  Running   │  │  Running   │                │
│  │  App:v2    │  │  App:v2    │  │  App:v2    │                │
│  └────────────┘  └────────────┘  └────────────┘                │
│         ▲              ▲               ▲                          │
│         └──────────────┴───────────────┘                         │
│                        │                                          │
│                  Load Balancer                                   │
│                  (Service)                                       │
└────────────────────┬─────────────────────────────────────────────┘
                     │
                     ▼
┌──────────────────────────────────────────────────────────────────┐
│                        END USERS                                  │
│              Access via: http://service-ip/api                   │
└──────────────────────────────────────────────────────────────────┘
```

---

## 📋 STEP-BY-STEP IMPLEMENTATION GUIDE

### PHASE 1: SETUP YOUR DEVELOPMENT ENVIRONMENT (Day 1-2)

#### 1.1 Install Required Software

**On Your Local Machine:**

```bash
# 1. Install Java 11
# Download from: https://adoptium.net/
java -version  # Verify installation

# 2. Install Maven
# Download from: https://maven.apache.org/download.cgi
mvn -version  # Verify installation

# 3. Install Git
# Download from: https://git-scm.com/
git --version  # Verify installation

# 4. Install Docker Desktop
# Download from: https://www.docker.com/products/docker-desktop
docker --version  # Verify installation

# 5. Install kubectl
# Follow: https://kubernetes.io/docs/tasks/tools/
kubectl version --client  # Verify installation

# 6. Install Minikube (for local Kubernetes)
# Download from: https://minikube.sigs.k8s.io/docs/start/
minikube version  # Verify installation
```

#### 1.2 Clone and Setup Project

```bash
# Create a new directory
mkdir devops-project
cd devops-project

# Initialize Git repository
git init

# Copy all project files here
# (Use the files I've created)

# Initialize Maven project
mvn clean install
```

---

### PHASE 2: BUILD AND TEST LOCALLY (Day 2-3)

#### 2.1 Build the Application

```bash
# Navigate to project directory
cd hackathon-management-system

# Clean and compile
mvn clean compile

# Run tests
mvn test

# Package the application
mvn package

# The JAR file will be created at:
# target/hackathon-management-system.jar
```

#### 2.2 Run Locally

```bash
# Run the application
java -jar target/hackathon-management-system.jar

# Application will start on http://localhost:8080
```

#### 2.3 Test the Application

```bash
# Open a new terminal

# Test health endpoint
curl http://localhost:8080/api/hackathons/health

# Expected response: "Hackathon Management System is running!"

# Get all hackathons (initially empty)
curl http://localhost:8080/api/hackathons

# Create a new hackathon
curl -X POST http://localhost:8080/api/hackathons \
  -H "Content-Type: application/json" \
  -d '{
    "name": "DevOps Hackathon 2024",
    "description": "Build CI/CD pipelines",
    "startDate": "2024-06-01",
    "endDate": "2024-06-03",
    "organizer": "Your College",
    "maxParticipants": 100,
    "status": "UPCOMING"
  }'

# Get all hackathons again
curl http://localhost:8080/api/hackathons

# You should see the hackathon you created!
```

**Screenshot Opportunity #1:** Application running locally with test results

---

### PHASE 3: DOCKER SETUP (Day 3-4)

#### 3.1 Build Docker Image

```bash
# Build the image
docker build -t hackathon-management-system:v1.0 .

# This will:
# 1. Use Maven to build the app
# 2. Create a lightweight Java runtime image
# 3. Copy the JAR file
# 4. Setup health checks

# View your image
docker images | grep hackathon
```

**Screenshot Opportunity #2:** Docker build output

#### 3.2 Run Docker Container

```bash
# Run the container
docker run -d \
  --name hackathon-app \
  -p 8080:8080 \
  hackathon-management-system:v1.0

# Check if it's running
docker ps

# View logs
docker logs hackathon-app

# Test the application
curl http://localhost:8080/api/hackathons/health
```

**Screenshot Opportunity #3:** Docker container running

#### 3.3 Push to Docker Hub

```bash
# Login to Docker Hub
docker login

# Tag your image
docker tag hackathon-management-system:v1.0 \
  <your-username>/hackathon-management-system:v1.0

# Push to Docker Hub
docker push <your-username>/hackathon-management-system:v1.0

# Also push as 'latest'
docker tag hackathon-management-system:v1.0 \
  <your-username>/hackathon-management-system:latest
docker push <your-username>/hackathon-management-system:latest
```

**Screenshot Opportunity #4:** Docker Hub showing your image

---

### PHASE 4: KUBERNETES SETUP (Day 4-6)

#### 4.1 Start Minikube

```bash
# Start Minikube cluster
minikube start --cpus=4 --memory=8192

# Enable metrics server (for HPA)
minikube addons enable metrics-server

# Verify cluster is running
kubectl cluster-info
kubectl get nodes
```

#### 4.2 Deploy to Kubernetes

```bash
# Navigate to k8s directory
cd k8s

# Create namespace
kubectl apply -f namespace.yaml

# Verify namespace
kubectl get namespaces

# Apply ConfigMap
kubectl apply -f configmap.yaml

# Apply Deployment
kubectl apply -f deployment.yaml

# Apply Service
kubectl apply -f service.yaml

# Apply HPA (optional)
kubectl apply -f hpa.yaml

# Or apply all at once:
kubectl apply -f .
```

#### 4.3 Verify Deployment

```bash
# Check all resources in the namespace
kubectl get all -n hackathon

# Check pods
kubectl get pods -n hackathon

# Expected output:
# NAME                                    READY   STATUS    RESTARTS   AGE
# hackathon-deployment-xxxxxx-xxxxx      1/1     Running   0          2m

# Check deployment
kubectl get deployment -n hackathon

# Check service
kubectl get svc -n hackathon

# Check detailed pod information
kubectl describe pod <pod-name> -n hackathon

# View logs
kubectl logs -f deployment/hackathon-deployment -n hackathon
```

**Screenshot Opportunity #5:** Kubernetes pods running

#### 4.4 Access the Application

```bash
# For Minikube, get the URL
minikube service hackathon-service -n hackathon --url

# Or use port forwarding
kubectl port-forward -n hackathon svc/hackathon-service 8080:80

# Test the application
curl http://localhost:8080/api/hackathons/health
```

**Screenshot Opportunity #6:** Application accessible via Kubernetes

---

### PHASE 5: ANSIBLE SETUP (Day 6-7)

#### 5.1 Install Ansible

```bash
# On Ubuntu/Debian
sudo apt update
sudo apt install ansible -y

# On macOS
brew install ansible

# Verify installation
ansible --version

# Install Kubernetes collection
ansible-galaxy collection install kubernetes.core
```

#### 5.2 Configure Ansible

```bash
# Navigate to ansible directory
cd ansible

# Update inventory.ini with your cluster details
# For Minikube, you can use:
# master-node ansible_host=127.0.0.1 ansible_connection=local

# Test connection
ansible -i inventory.ini all -m ping
```

#### 5.3 Deploy with Ansible

```bash
# Run the deployment playbook
ansible-playbook -i inventory.ini deploy.yaml

# The playbook will:
# 1. Create namespace
# 2. Apply ConfigMap
# 3. Apply Deployment
# 4. Apply Service
# 5. Apply HPA
# 6. Verify deployment
# 7. Show pod and service status
```

**Screenshot Opportunity #7:** Ansible playbook execution

#### 5.4 Test Rollback

```bash
# Rollback to previous version
ansible-playbook -i inventory.ini rollback.yaml
```

---

### PHASE 6: JENKINS CI/CD SETUP (Day 7-10)

#### 6.1 Install Jenkins

**Option A: Using Docker (Recommended for demo)**

```bash
# Run Jenkins in Docker
docker run -d \
  --name jenkins \
  -p 8080:8080 \
  -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  jenkins/jenkins:lts

# Get initial admin password
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword

# Access Jenkins at: http://localhost:8080
```

**Option B: Local Installation**
- Download from: https://www.jenkins.io/download/
- Follow installation instructions for your OS

#### 6.2 Configure Jenkins

**Initial Setup:**
1. Access http://localhost:8080
2. Enter admin password
3. Install suggested plugins
4. Create admin user

**Install Required Plugins:**
1. Dashboard → Manage Jenkins → Plugins
2. Available plugins tab
3. Install:
   - Docker Pipeline
   - Kubernetes CLI
   - Ansible
   - Git
   - Maven Integration
   - Pipeline

**Configure Tools:**

1. **Maven Configuration:**
   - Manage Jenkins → Tools → Maven installations
   - Add Maven → Name: Maven-3.8.6
   - Install automatically: ✓
   - Version: 3.8.6

2. **JDK Configuration:**
   - Tools → JDK installations
   - Add JDK → Name: JDK-11
   - Install automatically: ✓
   - Version: 11

3. **Docker Configuration:**
   - Tools → Docker installations
   - Add Docker
   - Install automatically: ✓

#### 6.3 Add Credentials

**Docker Hub Credentials:**
1. Manage Jenkins → Credentials
2. (global) → Add Credentials
3. Kind: Username with password
4. Username: <your-dockerhub-username>
5. Password: <your-dockerhub-password>
6. ID: docker-hub-credentials
7. Click Create

**Kubernetes Config:**
1. Copy your kubeconfig file
2. Add as Secret file credential
3. ID: kubeconfig

#### 6.4 Create Pipeline Job

1. **Create New Item:**
   - Dashboard → New Item
   - Name: hackathon-management-pipeline
   - Type: Pipeline
   - Click OK

2. **Configure Pipeline:**
   - General tab:
     - Description: "CI/CD Pipeline for Hackathon Management System"
   
   - Build Triggers:
     - ☑ GitHub hook trigger (if using GitHub)
     - ☑ Poll SCM: H/5 * * * * (every 5 minutes)
   
   - Pipeline:
     - Definition: Pipeline script from SCM
     - SCM: Git
     - Repository URL: <your-git-repo-url>
     - Branches: */main (or */master)
     - Script Path: Jenkinsfile

3. **Save Configuration**

#### 6.5 Run the Pipeline

```bash
# First, push your code to Git
git add .
git commit -m "Initial commit - DevOps project"
git remote add origin <your-repo-url>
git push -u origin main
```

**In Jenkins:**
1. Click on your pipeline job
2. Click "Build Now"
3. Watch the pipeline execute!

**Screenshot Opportunity #8:** Jenkins pipeline view

**Screenshot Opportunity #9:** Jenkins pipeline stages

**Screenshot Opportunity #10:** Jenkins console output

---

## 🎬 DEMONSTRATION FLOW

### For Your College Presentation/Demo:

#### Part 1: Introduction (2 minutes)
- Show the architecture diagram
- Explain each component
- Mention technologies used

#### Part 2: Application Demo (3 minutes)
```bash
# Show running application
curl http://<your-service-url>/api/hackathons/health

# Create a hackathon via API
curl -X POST http://<your-service-url>/api/hackathons \
  -H "Content-Type: application/json" \
  -d '{
    "name": "College Tech Fest 2024",
    "description": "Annual technology festival",
    "startDate": "2024-07-15",
    "endDate": "2024-07-17",
    "organizer": "Computer Science Department",
    "maxParticipants": 200,
    "status": "UPCOMING"
  }'

# Show all hackathons
curl http://<your-service-url>/api/hackathons | jq
```

#### Part 3: Git & Version Control (2 minutes)
```bash
# Show repository structure
tree -L 2

# Show commit history
git log --oneline --graph

# Show branches if any
git branch -a
```

#### Part 4: Maven Build (2 minutes)
```bash
# Show build process
mvn clean package

# Show generated artifacts
ls -lh target/
```

#### Part 5: Docker (3 minutes)
```bash
# Show Dockerfile
cat Dockerfile

# Show Docker images
docker images | grep hackathon

# Show running containers
docker ps

# Show container logs
docker logs hackathon-app
```

#### Part 6: Kubernetes (4 minutes)
```bash
# Show all YAML files
ls -l k8s/

# Show namespace
kubectl get ns

# Show all resources
kubectl get all -n hackathon

# Show detailed deployment
kubectl describe deployment hackathon-deployment -n hackathon

# Show scaling
kubectl get hpa -n hackathon

# Show service
kubectl get svc -n hackathon
```

#### Part 7: Ansible (2 minutes)
```bash
# Show playbook
cat ansible/deploy.yaml

# Show inventory
cat ansible/inventory.ini

# Run deployment
ansible-playbook -i ansible/inventory.ini ansible/deploy.yaml --check
```

#### Part 8: Jenkins Pipeline (5 minutes)
1. Open Jenkins dashboard
2. Show pipeline configuration
3. Click "Build Now"
4. Watch stages execute
5. Show Blue Ocean view (if installed)
6. Show console output
7. Show build history

#### Part 9: End-to-End Flow (3 minutes)
```bash
# Make a code change
echo "// New feature" >> src/main/java/com/hackathon/controller/HackathonController.java

# Commit and push
git add .
git commit -m "Added new feature"
git push

# Watch Jenkins auto-trigger
# Watch build progress
# Watch deployment to Kubernetes
# Verify new version is running
```

---

## 📊 WHAT EACH COMPONENT DOES

### 1. **Git (Version Control)**
- **Purpose**: Track code changes, collaborate with team
- **What it does**: Stores all your code, maintains history
- **In this project**: Central repository for all files

### 2. **Jenkins (CI/CD)**
- **Purpose**: Automate build, test, and deployment
- **What it does**: Monitors Git → Builds app → Tests → Deploys
- **In this project**: Orchestrates entire pipeline

### 3. **Maven (Build Tool)**
- **Purpose**: Compile Java code, manage dependencies
- **What it does**: Downloads libraries, compiles, runs tests, packages JAR
- **In this project**: Builds Spring Boot application

### 4. **Docker (Containerization)**
- **Purpose**: Package application with all dependencies
- **What it does**: Creates isolated, portable containers
- **In this project**: Wraps JAR file + Java runtime in container

### 5. **Kubernetes (Orchestration)**
- **Purpose**: Manage containers at scale
- **What it does**: Deploys, scales, monitors containers
- **In this project**: Runs 3 replicas, load balances, auto-scales

### 6. **Ansible (Automation)**
- **Purpose**: Automate infrastructure tasks
- **What it does**: Deploys to Kubernetes, configures servers
- **In this project**: Deploys app to K8s cluster

---

## 🔄 HOW THE PIPELINE WORKS

### Detailed Flow:

1. **Developer commits code**
   ```
   Developer → git push → GitHub/GitLab
   ```

2. **Jenkins detects change**
   ```
   Webhook/Poll → Jenkins triggered
   ```

3. **Checkout stage**
   ```
   Jenkins → git clone repository
   ```

4. **Build stage**
   ```
   mvn clean compile → Compiles Java files
   ```

5. **Test stage**
   ```
   mvn test → Runs JUnit tests
   ```

6. **Package stage**
   ```
   mvn package → Creates hackathon-management-system.jar
   ```

7. **Docker build**
   ```
   docker build -t app:${BUILD_NUMBER}
   ```

8. **Docker push**
   ```
   docker push registry/app:${BUILD_NUMBER}
   ```

9. **Ansible deployment**
   ```
   ansible-playbook → kubectl apply -f k8s/
   ```

10. **Kubernetes updates**
    ```
    Rolling update → Old pods → New pods
    ```

11. **Verification**
    ```
    Health check → Success!
    ```

---

## 💡 KEY CONCEPTS EXPLAINED

### CI (Continuous Integration)
- **What**: Automatically build and test code on every commit
- **Why**: Catch bugs early, ensure code quality
- **How**: Jenkins monitors Git, builds on every push

### CD (Continuous Deployment/Delivery)
- **What**: Automatically deploy tested code to production
- **Why**: Fast releases, reduce manual errors
- **How**: Pipeline deploys to Kubernetes after tests pass

### Containerization
- **What**: Package app with all dependencies
- **Why**: "Works on my machine" → Works everywhere
- **How**: Docker creates isolated environments

### Orchestration
- **What**: Manage many containers
- **Why**: Scale, load balance, self-heal
- **How**: Kubernetes manages container lifecycle

### Infrastructure as Code
- **What**: Define infrastructure in files (YAML)
- **Why**: Version control, repeatability
- **How**: K8s YAML files, Ansible playbooks

---

## 📝 COMMON INTERVIEW QUESTIONS & ANSWERS

### Q1: Why did you choose these technologies?
**Answer:** 
- Git: Industry standard for version control
- Jenkins: Most popular CI/CD tool, free and open-source
- Maven: Standard build tool for Java projects
- Docker: Platform-independent containerization
- Kubernetes: Industry-standard orchestration
- Ansible: Simple YAML-based automation

### Q2: How does the rolling update work?
**Answer:**
Kubernetes creates new pods with updated image → Waits for them to be ready → Terminates old pods → Zero downtime deployment

### Q3: What happens if deployment fails?
**Answer:**
- Jenkins pipeline stops at failed stage
- Kubernetes keeps old version running
- Can rollback using: `kubectl rollout undo deployment/hackathon-deployment -n hackathon`
- Ansible rollback playbook available

### Q4: How do you ensure security?
**Answer:**
- Docker: Non-root user, minimal base image
- Kubernetes: Resource limits, health checks
- Jenkins: Credentials management
- Git: No secrets in code, use environment variables

### Q5: How does auto-scaling work?
**Answer:**
HPA (Horizontal Pod Autoscaler) monitors CPU/memory → If > 70% → Adds pods → If < threshold → Removes pods → Min 2, Max 10 replicas

---

## 🎯 SUCCESS CRITERIA

Your project is successful if:
- [ ] Application builds with Maven
- [ ] Tests pass
- [ ] Docker image created
- [ ] Container runs successfully
- [ ] Kubernetes deploys 3 replicas
- [ ] Load balancer works
- [ ] Jenkins pipeline completes all stages
- [ ] Ansible playbook executes
- [ ] Application accessible via service URL
- [ ] Health check returns 200 OK

---

## 🚨 TROUBLESHOOTING GUIDE

### Maven Issues
```bash
# Clear Maven cache
rm -rf ~/.m2/repository

# Rebuild
mvn clean install -U
```

### Docker Issues
```bash
# Clear Docker cache
docker system prune -a

# Rebuild without cache
docker build --no-cache -t hackathon .
```

### Kubernetes Issues
```bash
# Check pod logs
kubectl logs <pod-name> -n hackathon

# Describe pod for events
kubectl describe pod <pod-name> -n hackathon

# Delete and recreate
kubectl delete -f k8s/
kubectl apply -f k8s/
```

### Jenkins Issues
```bash
# Restart Jenkins
docker restart jenkins

# Check Jenkins logs
docker logs jenkins
```

---

## 📅 RECOMMENDED TIMELINE

- **Day 1-2**: Setup environment, understand code
- **Day 3-4**: Maven build, Docker setup
- **Day 4-6**: Kubernetes deployment
- **Day 6-7**: Ansible automation
- **Day 7-9**: Jenkins pipeline
- **Day 10**: Testing, screenshots, documentation
- **Day 11**: Prepare presentation
- **Day 12**: Final demo practice

---

## ✅ FINAL CHECKLIST

Before submission:
- [ ] Git repository created and code pushed
- [ ] README.md completed
- [ ] All screenshots taken and organized
- [ ] Jenkins pipeline runs successfully
- [ ] Docker images in registry
- [ ] Kubernetes deployment verified
- [ ] Ansible playbook tested
- [ ] Demo video recorded (if required)
- [ ] Documentation reviewed
- [ ] Presentation prepared

---

**You're now ready to implement and present your DevOps project! Good luck! 🚀**
