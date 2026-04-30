# Single-stage Docker build using pre-built JAR
FROM eclipse-temurin:11-jre-jammy
WORKDIR /app

# Copy the JAR file that was built by Maven locally
COPY target/hackathon-management-system.jar app.jar

# Create non-root user for security
RUN groupadd -r appuser && useradd -r -g appuser appuser
RUN chown -R appuser:appuser /app
USER appuser

# Expose port
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "app.jar"]