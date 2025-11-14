# Optimized multi-stage build for FPT Employee Management System

# Stage 1: Build the application with Maven
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app

# Copy only pom.xml first for better layer caching
COPY pom.xml .
# Download dependencies (this layer will be cached if pom.xml doesn't change)
RUN mvn dependency:go-offline -B -q

# Copy source code
COPY src ./src
# Build application with optimizations
RUN mvn clean package -DskipTests -B -q
# Copy the built JAR (Spring Boot creates csw-0.0.1-SNAPSHOT.jar)
RUN cp /app/target/csw-*.jar /app/app.jar

# Stage 2: Optimized runtime image
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Install curl for health checks (lighter than wget)
RUN apk add --no-cache curl && \
    addgroup -S spring && \
    adduser -S spring -G spring && \
    chown -R spring:spring /app

USER spring:spring

# Copy the JAR from build stage
COPY --from=build --chown=spring:spring /app/app.jar app.jar

# JVM optimizations for containers
ENV JAVA_OPTS="-XX:+UseContainerSupport \
               -XX:MaxRAMPercentage=75.0 \
               -XX:+UseG1GC \
               -XX:+UseStringDeduplication \
               -Djava.security.egd=file:/dev/./urandom \
               -Dspring.backgroundpreinitializer.ignore=true"

# Expose port
EXPOSE 8080

# Health check using curl (more reliable in Alpine)
HEALTHCHECK --interval=30s --timeout=3s --start-period=60s --retries=3 \
  CMD curl -f http://localhost:8080/api/employees || exit 1

# Use exec form for proper signal handling
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar app.jar"]

