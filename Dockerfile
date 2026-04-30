# Multi-stage Docker build for optimized image size

# Stage 1: Build the application
FROM maven:3.8.6-openjdk-11-slim AS build
WORKDIR /app

# Copy pom.xml and download dependencies (cached layer)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code and build
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Create runtime image
FROM openjdk:11-jre-slim
WORKDIR /app

# Copy jar from build stage
COPY --from=build /app/target/hackathon-management-system.jar app.jar

# Create non-root user for security
RUN groupadd -r appuser && useradd -r -g appuser appuser
RUN chown -R appuser:appuser /app
USER appuser

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
  CMD curl -f http://localhost:8080/api/hackathons/health || exit 1

# Run the application
ENTRYPOINT ["java", "-jar", "app.jar"]
