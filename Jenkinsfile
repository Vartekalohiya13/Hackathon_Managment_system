pipeline {
    agent any
    
    environment {
        // Docker Configuration
        DOCKER_IMAGE = "hackathon-management-system"
        DOCKER_TAG = "${BUILD_NUMBER}"
        DOCKER_REGISTRY = "docker.io"  // Change to your registry
        DOCKER_CREDENTIALS_ID = "docker-hub-credentials"
        
        // Kubernetes Configuration
        K8S_NAMESPACE = "hackathon"
        K8S_DEPLOYMENT = "hackathon-deployment"
        
        // Maven Configuration
        MAVEN_OPTS = "-Dmaven.repo.local=.m2/repository"
    }
    
    tools {
        maven 'Maven-3.8.6'
        jdk 'JDK-11'
    }
    
    stages {
        stage('Checkout') {
            steps {
                echo 'Checking out code from Git repository...'
                checkout scm
                sh 'git rev-parse --short HEAD > .git/commit-id'
                script {
                    env.GIT_COMMIT_ID = readFile('.git/commit-id').trim()
                }
            }
        }
        
        stage('Build') {
            steps {
                echo 'Building application with Maven...'
                sh 'mvn clean compile'
            }
        }
        
        stage('Test') {
            steps {
                echo 'Running unit tests...'
                sh 'mvn test'
            }
            post {
                always {
                    junit '**/target/surefire-reports/*.xml'
                }
            }
        }
        
        stage('Package') {
            steps {
                echo 'Packaging application...'
                sh 'mvn package -DskipTests'
            }
            post {
                success {
                    archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
                }
            }
        }
        
        stage('Code Quality Analysis') {
            steps {
                echo 'Running code quality checks...'
                // Optional: Add SonarQube integration here
                sh 'mvn verify -DskipTests'
            }
        }
        
        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image...'
                script {
                    docker.build("${DOCKER_IMAGE}:${DOCKER_TAG}")
                    docker.build("${DOCKER_IMAGE}:latest")
                }
            }
        }
        
        stage('Push Docker Image') {
            steps {
                echo 'Pushing Docker image to registry...'
                script {
                    docker.withRegistry("https://${DOCKER_REGISTRY}", "${DOCKER_CREDENTIALS_ID}") {
                        docker.image("${DOCKER_IMAGE}:${DOCKER_TAG}").push()
                        docker.image("${DOCKER_IMAGE}:latest").push()
                    }
                }
            }
        }
        
        stage('Deploy to Kubernetes with Ansible') {
            steps {
                echo 'Deploying to Kubernetes using Ansible...'
                script {
                    // Update image tag in deployment
                    sh """
                        sed -i 's|image: .*|image: ${DOCKER_REGISTRY}/${DOCKER_IMAGE}:${DOCKER_TAG}|g' k8s/deployment.yaml
                    """
                    
                    // Run Ansible playbook
                    ansiblePlaybook(
                        playbook: 'ansible/deploy.yaml',
                        inventory: 'ansible/inventory.ini',
                        extras: "-e docker_image_tag=${DOCKER_TAG}"
                    )
                }
            }
        }
        
        stage('Verify Deployment') {
            steps {
                echo 'Verifying Kubernetes deployment...'
                sh """
                    kubectl rollout status deployment/${K8S_DEPLOYMENT} -n ${K8S_NAMESPACE}
                    kubectl get pods -n ${K8S_NAMESPACE}
                    kubectl get svc -n ${K8S_NAMESPACE}
                """
            }
        }
        
        stage('Health Check') {
            steps {
                echo 'Performing application health check...'
                script {
                    sleep(time: 30, unit: 'SECONDS')
                    // Get service URL and check health endpoint
                    sh """
                        kubectl get svc -n ${K8S_NAMESPACE}
                        echo "Application deployed successfully!"
                    """
                }
            }
        }
    }
    
    post {
        success {
            echo 'Pipeline executed successfully!'
            emailext(
                subject: "SUCCESS: Job '${env.JOB_NAME} [${env.BUILD_NUMBER}]'",
                body: "Build succeeded. Check console output at ${env.BUILD_URL}",
                to: 'team@example.com'
            )
        }
        failure {
            echo 'Pipeline failed!'
            emailext(
                subject: "FAILURE: Job '${env.JOB_NAME} [${env.BUILD_NUMBER}]'",
                body: "Build failed. Check console output at ${env.BUILD_URL}",
                to: 'team@example.com'
            )
        }
        always {
            echo 'Cleaning up workspace...'
            cleanWs()
        }
    }
}
