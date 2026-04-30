#!/bin/bash

# Quick Start Script for Hackathon Management System

echo "==========================================="
echo "Hackathon Management System - Quick Start"
echo "==========================================="
echo ""

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Check prerequisites
echo "Checking prerequisites..."
echo ""

if command_exists java; then
    echo "✓ Java installed: $(java -version 2>&1 | head -n 1)"
else
    echo "✗ Java not found. Please install Java 11 or higher"
    exit 1
fi

if command_exists mvn; then
    echo "✓ Maven installed: $(mvn -version | head -n 1)"
else
    echo "✗ Maven not found. Please install Maven"
    exit 1
fi

if command_exists docker; then
    echo "✓ Docker installed: $(docker --version)"
else
    echo "✗ Docker not found. Please install Docker"
    exit 1
fi

echo ""
echo "All prerequisites satisfied!"
echo ""

# Menu
echo "Choose an option:"
echo "1. Build and run with Maven"
echo "2. Build and run with Docker"
echo "3. Build and run with Docker Compose"
echo "4. Deploy to Kubernetes (Minikube)"
echo "5. Run all tests"
echo ""
read -p "Enter your choice (1-5): " choice

case $choice in
    1)
        echo ""
        echo "Building with Maven..."
        mvn clean package
        echo ""
        echo "Starting application..."
        java -jar target/hackathon-management-system.jar
        ;;
    2)
        echo ""
        echo "Building Docker image..."
        docker build -t hackathon-management-system:latest .
        echo ""
        echo "Running Docker container..."
        docker run -d --name hackathon-app -p 8080:8080 hackathon-management-system:latest
        echo ""
        echo "Application started! Access at http://localhost:8080"
        echo ""
        echo "View logs: docker logs -f hackathon-app"
        echo "Stop: docker stop hackathon-app"
        echo "Remove: docker rm hackathon-app"
        ;;
    3)
        echo ""
        echo "Starting with Docker Compose..."
        docker-compose up -d
        echo ""
        echo "Application started! Access at http://localhost:8080"
        echo ""
        echo "View logs: docker-compose logs -f"
        echo "Stop: docker-compose down"
        ;;
    4)
        echo ""
        echo "Deploying to Kubernetes..."
        
        # Check if minikube is running
        if ! minikube status >/dev/null 2>&1; then
            echo "Starting Minikube..."
            minikube start --cpus=4 --memory=8192
        fi
        
        echo "Deploying to Kubernetes..."
        kubectl apply -f k8s/
        
        echo ""
        echo "Waiting for deployment to be ready..."
        kubectl wait --for=condition=available --timeout=300s deployment/hackathon-deployment -n hackathon
        
        echo ""
        echo "Deployment complete!"
        echo ""
        echo "Get service URL: minikube service hackathon-service -n hackathon --url"
        echo "View pods: kubectl get pods -n hackathon"
        echo "View logs: kubectl logs -f deployment/hackathon-deployment -n hackathon"
        ;;
    5)
        echo ""
        echo "Running tests..."
        mvn test
        echo ""
        echo "Building application..."
        mvn clean package
        echo ""
        echo "Building Docker image..."
        docker build -t hackathon-management-system:test .
        echo ""
        echo "All tests completed!"
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac
