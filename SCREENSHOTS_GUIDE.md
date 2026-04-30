# SCREENSHOTS GUIDE

This document lists all the screenshots you need to capture for your project submission.

## 📸 Required Screenshots

### 1. Git & Version Control (3 screenshots)

#### Screenshot 1.1: Repository Structure
```bash
# Command to run
tree -L 3 -I 'target|node_modules'

# Or
ls -R

# What to capture: Directory structure showing all files
```

#### Screenshot 1.2: Git Commit History
```bash
# Command to run
git log --oneline --graph --all --decorate

# What to capture: Commit history with graph
```

#### Screenshot 1.3: Git Repository on GitHub/GitLab
```
# What to capture: 
- Repository homepage showing README
- Files and folders
- Commit count
```

---

### 2. Maven Build (2 screenshots)

#### Screenshot 2.1: Maven Build Output
```bash
# Command to run
mvn clean package

# What to capture:
- Build success message
- Tests run summary
- Build time
```

#### Screenshot 2.2: Maven Test Results
```bash
# Command to run
mvn test

# What to capture:
- Test execution output
- Tests passed/failed count
```

---

### 3. Docker (4 screenshots)

#### Screenshot 3.1: Docker Build
```bash
# Command to run
docker build -t hackathon-management-system:latest .

# What to capture:
- Build steps execution
- Successfully built message
- Image ID
```

#### Screenshot 3.2: Docker Images
```bash
# Command to run
docker images | grep hackathon

# What to capture:
- Image name
- Tag
- Size
- When created
```

#### Screenshot 3.3: Docker Container Running
```bash
# Command to run
docker ps

# What to capture:
- Container ID
- Image name
- Status (Up)
- Ports (8080:8080)
```

#### Screenshot 3.4: Docker Logs
```bash
# Command to run
docker logs hackathon-app

# What to capture:
- Spring Boot startup logs
- Application started message
- Port information
```

---

### 4. Kubernetes (6 screenshots)

#### Screenshot 4.1: Kubernetes Namespace
```bash
# Command to run
kubectl get namespaces

# What to capture:
- hackathon namespace in the list
```

#### Screenshot 4.2: Kubernetes Pods
```bash
# Command to run
kubectl get pods -n hackathon

# What to capture:
- Pod names
- Ready status (1/1)
- Running status
- Age
```

#### Screenshot 4.3: Kubernetes Deployments
```bash
# Command to run
kubectl get deployments -n hackathon

# What to capture:
- Deployment name
- Ready replicas (3/3)
- Up-to-date
- Available
```

#### Screenshot 4.4: Kubernetes Services
```bash
# Command to run
kubectl get svc -n hackathon

# What to capture:
- Service name
- Type (LoadBalancer)
- Cluster IP
- External IP
- Ports
```

#### Screenshot 4.5: Kubernetes Detailed Pod Info
```bash
# Command to run
kubectl describe pod <pod-name> -n hackathon

# What to capture:
- Pod status
- Container info
- Events showing successful deployment
```

#### Screenshot 4.6: Kubernetes All Resources
```bash
# Command to run
kubectl get all -n hackathon

# What to capture:
- Pods, Services, Deployments, ReplicaSets
- All showing healthy status
```

---

### 5. Jenkins Pipeline (5 screenshots)

#### Screenshot 5.1: Jenkins Dashboard
```
# What to capture:
- Jenkins homepage
- Pipeline job visible
- Build history
```

#### Screenshot 5.2: Pipeline Configuration
```
# What to capture:
- Pipeline configuration page
- SCM settings
- Jenkinsfile path
```

#### Screenshot 5.3: Pipeline Stage View
```
# What to capture:
- All pipeline stages
- Stage status (green checkmarks)
- Time taken for each stage
```

#### Screenshot 5.4: Pipeline Console Output
```
# What to capture:
- Build logs
- Successful completion message
- Key stages execution
```

#### Screenshot 5.5: Blue Ocean View (Optional but impressive)
```
# What to capture:
- Blue Ocean pipeline visualization
- All stages in flow
```

---

### 6. Ansible (2 screenshots)

#### Screenshot 6.1: Ansible Playbook Execution
```bash
# Command to run
ansible-playbook -i ansible/inventory.ini ansible/deploy.yaml

# What to capture:
- PLAY and TASK names
- ok/changed status for each task
- PLAY RECAP showing success
```

#### Screenshot 6.2: Ansible Inventory
```bash
# Command to run
cat ansible/inventory.ini

# What to capture:
- Inventory file content showing hosts
```

---

### 7. Application Running (4 screenshots)

#### Screenshot 7.1: Health Check Response
```bash
# Command to run
curl http://localhost:8080/api/hackathons/health

# What to capture:
- Response: "Hackathon Management System is running!"
```

#### Screenshot 7.2: GET All Hackathons
```bash
# Command to run
curl http://localhost:8080/api/hackathons | jq

# What to capture:
- JSON response with list of hackathons
```

#### Screenshot 7.3: POST Create Hackathon
```bash
# Command to run
curl -X POST http://localhost:8080/api/hackathons \
  -H "Content-Type: application/json" \
  -d '{
    "name": "DevOps Hackathon 2024",
    "description": "Build CI/CD pipelines",
    "startDate": "2024-06-01",
    "endDate": "2024-06-03",
    "organizer": "Tech College",
    "maxParticipants": 100,
    "status": "UPCOMING"
  }' | jq

# What to capture:
- Created hackathon JSON with ID
```

#### Screenshot 7.4: Application in Browser (Optional)
```
# What to capture:
- Browser showing H2 console at http://localhost:8080/h2-console
- Or Postman showing API tests
```

---

### 8. Integration Screenshots (3 screenshots)

#### Screenshot 8.1: End-to-End Flow Diagram
```
# What to capture:
- Draw or screenshot the architecture diagram
- Show: Git → Jenkins → Docker → Kubernetes flow
```

#### Screenshot 8.2: Monitoring (Optional)
```bash
# If you set up monitoring
kubectl top pods -n hackathon

# What to capture:
- Resource usage (CPU, Memory)
```

#### Screenshot 8.3: Auto-Scaling
```bash
# Command to run
kubectl get hpa -n hackathon

# What to capture:
- HPA status
- Current/Target metrics
- Min/Max replicas
```

---

## 📋 Screenshot Organization

Create a folder structure:
```
screenshots/
├── 01-git/
│   ├── repo-structure.png
│   ├── commit-history.png
│   └── github-repo.png
├── 02-maven/
│   ├── build-output.png
│   └── test-results.png
├── 03-docker/
│   ├── build.png
│   ├── images.png
│   ├── running.png
│   └── logs.png
├── 04-kubernetes/
│   ├── namespace.png
│   ├── pods.png
│   ├── deployments.png
│   ├── services.png
│   ├── pod-details.png
│   └── all-resources.png
├── 05-jenkins/
│   ├── dashboard.png
│   ├── config.png
│   ├── stage-view.png
│   ├── console.png
│   └── blue-ocean.png
├── 06-ansible/
│   ├── playbook-execution.png
│   └── inventory.png
├── 07-application/
│   ├── health-check.png
│   ├── get-all.png
│   ├── create.png
│   └── browser.png
└── 08-integration/
    ├── architecture.png
    ├── monitoring.png
    └── autoscaling.png
```

---

## 🎥 Video Demo Script

If recording a video demo, follow this script:

### Introduction (30 seconds)
"Hello, I'm [Your Name]. This is my DevOps CI/CD pipeline project for Hackathon Management System, integrating Git, Jenkins, Maven, Docker, Kubernetes, and Ansible."

### Repository Tour (1 minute)
- Show Git repository structure
- Explain key folders (src, k8s, ansible)
- Show Jenkinsfile, Dockerfile

### Build Process (1 minute)
- Run Maven build
- Show successful compilation
- Display test results

### Docker Demo (1.5 minutes)
- Build Docker image
- Show image in Docker Desktop
- Run container
- Test application

### Kubernetes Demo (2 minutes)
- Show Minikube running
- Deploy to Kubernetes
- Show pods, services
- Access application via service

### Jenkins Pipeline (2 minutes)
- Show Jenkins dashboard
- Trigger pipeline build
- Walk through stages
- Show successful deployment

### Ansible Demo (1 minute)
- Show playbook
- Execute deployment
- Show verification tasks

### Application Testing (1 minute)
- Test health endpoint
- Create hackathon via API
- Show data persistence

### Conclusion (30 seconds)
"This project demonstrates complete DevOps automation from code commit to production deployment. Thank you!"

**Total: ~10 minutes**

---

## 📱 Tools for Screenshots

- **Windows**: Snipping Tool, Win + Shift + S
- **Mac**: Cmd + Shift + 4
- **Linux**: gnome-screenshot, Flameshot
- **Terminal**: Use `script` command to record sessions
- **Screen Recording**: OBS Studio, QuickTime (Mac), Windows Game Bar

---

## ✅ Quality Checklist

Before submitting screenshots:
- [ ] All text is readable
- [ ] Terminal has good color contrast
- [ ] Crop unnecessary parts
- [ ] Highlight important sections (optional)
- [ ] Consistent screenshot dimensions
- [ ] Organized in folders
- [ ] Named descriptively
- [ ] Include timestamps if relevant

---

Good luck with your screenshots! 📸
