# Hackathon Management System - DevOps Project

## 📋 Project Overview

This is a complete DevOps CI/CD pipeline implementation for an **Inhouse Hackathon/Competition Management System**. The project demonstrates the integration of modern DevOps tools and practices including Git, Jenkins, Maven, Docker, Kubernetes, and Ansible.

### Application Features
- RESTful API for managing hackathons (CRUD operations)
- Spring Boot backend with H2 in-memory database
- Health check endpoints
- Containerized deployment
- Auto-scaling capabilities

---

## 🛠️ Technology Stack

| Category | Technology |
|----------|-----------|
| **Version Control** | Git |
| **CI/CD** | Jenkins |
| **Build Tool** | Maven |
| **Application Framework** | Spring Boot 2.7.14 |
| **Containerization** | Docker |
| **Orchestration** | Kubernetes |
| **Configuration Management** | Ansible |
| **Database** | H2 (In-Memory) |
| **Language** | Java 11 |

---

## 📁 Project Structure

```
hackathon-management-system/
├── src/
│   └── main/
│       ├── java/com/hackathon/
│       │   ├── HackathonManagementApplication.java
│       │   ├── controller/
│       │   │   └── HackathonController.java
│       │   ├── model/
│       │   │   └── Hackathon.java
│       │   ├── repository/
│       │   │   └── HackathonRepository.java
│       │   └── service/
│       │       └── HackathonService.java
│       └── resources/
│           └── application.properties
├── k8s/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── configmap.yaml
│   └── hpa.yaml
├── ansible/
│   ├── deploy.yaml
│   ├── rollback.yaml
│   ├── inventory.ini
│   └── ansible.cfg
├── Dockerfile
├── Jenkinsfile
├── pom.xml
├── docker-compose.yaml
└── README.md
```

---

## 🚀 Getting Started

### Prerequisites

1. **Development Environment:**
   - Java 11 or higher
   - Maven 3.6+
   - Git
   - Docker Desktop
   - kubectl (Kubernetes CLI)

2. **DevOps Infrastructure:**
   - Jenkins Server
   - Kubernetes Cluster (Minikube/Kind for local, or cloud provider)
   - Docker Registry (Docker Hub/Private Registry)
   - Ansible installed on deployment machine

---

## 📝 Step-by-Step Setup Guide

### 1. Clone the Repository

```bash
git clone <your-repository-url>
cd hackathon-management-system
```

### 2. Local Development & Testing

#### Build the Application
```bash
mvn clean package
```

#### Run Locally
```bash
java -jar target/hackathon-management-system.jar
```

#### Test the Application
```bash
# Health Check
curl http://localhost:8080/api/hackathons/health

# Get All Hackathons
curl http://localhost:8080/api/hackathons

# Create a Hackathon
curl -X POST http://localhost:8080/api/hackathons \
  -H "Content-Type: application/json" \
  -d '{
    "name": "DevOps Hackathon 2024",
    "description": "Build amazing DevOps pipelines",
    "startDate": "2024-06-01",
    "endDate": "2024-06-03",
    "organizer": "Tech College",
    "maxParticipants": 100,
    "status": "UPCOMING"
  }'
```

### 3. Docker Setup

#### Build Docker Image
```bash
docker build -t hackathon-management-system:latest .
```

#### Run with Docker Compose
```bash
docker-compose up -d
```

#### Test Docker Container
```bash
docker ps
docker logs hackathon-app
curl http://localhost:8080/api/hackathons/health
```

#### Push to Docker Hub
```bash
docker login
docker tag hackathon-management-system:latest <your-dockerhub-username>/hackathon-management-system:latest
docker push <your-dockerhub-username>/hackathon-management-system:latest
```

### 4. Kubernetes Setup

#### Start Minikube (for local testing)
```bash
minikube start --cpus=4 --memory=8192
minikube addons enable metrics-server
```

#### Deploy to Kubernetes
```bash
# Create namespace
kubectl apply -f k8s/namespace.yaml

# Apply all manifests
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/hpa.yaml
```

#### Verify Deployment
```bash
# Check namespace
kubectl get namespaces

# Check all resources
kubectl get all -n hackathon

# Check pods
kubectl get pods -n hackathon

# Check services
kubectl get svc -n hackathon

# Check deployment status
kubectl rollout status deployment/hackathon-deployment -n hackathon

# View logs
kubectl logs -f deployment/hackathon-deployment -n hackathon
```

#### Access the Application
```bash
# Get service URL (Minikube)
minikube service hackathon-service -n hackathon --url

# Port forward (alternative)
kubectl port-forward -n hackathon svc/hackathon-service 8080:80
```

### 5. Ansible Configuration

#### Update Inventory
Edit `ansible/inventory.ini` with your Kubernetes cluster details:
```ini
[k8s_master]
master-node ansible_host=<YOUR_MASTER_IP> ansible_user=ubuntu
```

#### Install Ansible Kubernetes Collection
```bash
ansible-galaxy collection install kubernetes.core
```

#### Deploy with Ansible
```bash
cd ansible
ansible-playbook -i inventory.ini deploy.yaml -e "docker_image_tag=latest"
```

#### Rollback with Ansible
```bash
ansible-playbook -i inventory.ini rollback.yaml
```

### 6. Jenkins Pipeline Setup

#### Install Jenkins Plugins
1. Docker Pipeline
2. Kubernetes CLI
3. Ansible
4. Git
5. Maven Integration
6. Pipeline

#### Configure Jenkins

1. **Add Docker Hub Credentials:**
   - Go to Jenkins → Manage Jenkins → Credentials
   - Add Docker Hub credentials with ID: `docker-hub-credentials`

2. **Configure Maven:**
   - Manage Jenkins → Global Tool Configuration
   - Add Maven 3.8.6

3. **Configure JDK:**
   - Add JDK 11

4. **Create Pipeline Job:**
   - New Item → Pipeline
   - Pipeline → Definition → Pipeline script from SCM
   - SCM: Git
   - Repository URL: `<your-repo-url>`
   - Script Path: `Jenkinsfile`

5. **Configure Kubernetes:**
   - Install kubectl on Jenkins server
   - Configure kubeconfig for cluster access

#### Run the Pipeline
1. Click "Build Now"
2. Monitor the pipeline stages
3. Check console output for each stage

---

## 🔄 CI/CD Pipeline Flow

```
┌─────────────┐
│  Developer  │
│  Git Push   │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│                    JENKINS PIPELINE                      │
├─────────────────────────────────────────────────────────┤
│  1. Checkout Code from Git                              │
│  2. Build Application (Maven Compile)                   │
│  3. Run Unit Tests                                      │
│  4. Package Application (Maven Package)                 │
│  5. Code Quality Analysis                               │
│  6. Build Docker Image                                  │
│  7. Push to Docker Registry                             │
│  8. Deploy to Kubernetes using Ansible                  │
│  9. Verify Deployment                                   │
│ 10. Health Check                                        │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│              KUBERNETES CLUSTER                          │
├─────────────────────────────────────────────────────────┤
│  • Rolling Update Deployment                            │
│  • Auto-scaling (HPA)                                   │
│  • Load Balancing                                       │
│  • Health Monitoring                                    │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────┐
│   Application   │
│     Running     │
└─────────────────┘
```

---

## 📊 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/hackathons` | Get all hackathons |
| GET | `/api/hackathons/{id}` | Get hackathon by ID |
| POST | `/api/hackathons` | Create new hackathon |
| PUT | `/api/hackathons/{id}` | Update hackathon |
| DELETE | `/api/hackathons/{id}` | Delete hackathon |
| GET | `/api/hackathons/status/{status}` | Get by status |
| GET | `/api/hackathons/health` | Health check |

---

## 🎯 Demo Script

### For Live Demo or Recording:

1. **Show Git Repository:**
   ```bash
   git log --oneline --graph --all
   ```

2. **Build Application:**
   ```bash
   mvn clean package
   ```

3. **Build Docker Image:**
   ```bash
   docker build -t hackathon-management-system .
   docker images | grep hackathon
   ```

4. **Run Container:**
   ```bash
   docker-compose up -d
   docker ps
   ```

5. **Test Application:**
   ```bash
   curl http://localhost:8080/api/hackathons/health
   ```

6. **Deploy to Kubernetes:**
   ```bash
   kubectl apply -f k8s/
   kubectl get all -n hackathon
   ```

7. **Show Jenkins Pipeline:**
   - Open Jenkins dashboard
   - Show pipeline execution
   - Display console output

8. **Test Live Application:**
   ```bash
   # Create hackathon
   curl -X POST http://<service-url>/api/hackathons \
     -H "Content-Type: application/json" \
     -d '{...}'
   
   # Get all hackathons
   curl http://<service-url>/api/hackathons
   ```

---

## 📸 Screenshots to Capture

1. **Git Repository:**
   - Repository structure
   - Commit history
   - Branches

2. **Jenkins Pipeline:**
   - Pipeline view
   - Stage view
   - Console output
   - Build history

3. **Docker:**
   - Docker images list
   - Container running
   - Docker logs

4. **Kubernetes:**
   - Pods status
   - Services
   - Deployments
   - HPA status

5. **Application:**
   - Health check response
   - API responses
   - H2 console (if showing)

---

## 🔧 Troubleshooting

### Common Issues:

1. **Maven Build Fails:**
   ```bash
   mvn clean install -U
   ```

2. **Docker Build Issues:**
   ```bash
   docker system prune -a
   docker build --no-cache -t hackathon-management-system .
   ```

3. **Kubernetes Pods Not Starting:**
   ```bash
   kubectl describe pod <pod-name> -n hackathon
   kubectl logs <pod-name> -n hackathon
   ```

4. **Service Not Accessible:**
   ```bash
   kubectl get svc -n hackathon
   kubectl port-forward -n hackathon svc/hackathon-service 8080:80
   ```

---

## 🎓 Learning Outcomes

This project demonstrates:
- ✅ Version control with Git
- ✅ Continuous Integration with Jenkins
- ✅ Build automation with Maven
- ✅ Containerization with Docker
- ✅ Container orchestration with Kubernetes
- ✅ Configuration management with Ansible
- ✅ Infrastructure as Code
- ✅ Automated deployments
- ✅ Health monitoring
- ✅ Auto-scaling

---

## 📚 References

- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [Docker Documentation](https://docs.docker.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Jenkins Documentation](https://www.jenkins.io/doc/)
- [Ansible Documentation](https://docs.ansible.com/)

---

## 👥 Contributors

- Your Name
- College Name
- Course & Year

---

## 📄 License

This project is for educational purposes.

---

## 🆘 Support

For issues or questions, please contact:
- Email: your.email@example.com
- GitHub Issues: <repository-url>/issues

---

**Good Luck with your DevOps Project! 🚀**
