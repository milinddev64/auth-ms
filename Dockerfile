# ---- Stage 1: Build ----
FROM maven:3.9-eclipse-temurin-25 AS build

WORKDIR /app

# Copy dependency descriptors first for better layer caching
COPY pom.xml .
# COPY .mvn .mvn
# COPY mvnw .
# RUN chmod +x mvnw
# RUN ./mvnw dependency:go-offline -B
# Note: Since auth-ms was generated directly via Maven/Initializr it might not have mvnw wrappers initialized.
# We'll use the Maven container's native mvn command for building.
RUN mvn dependency:go-offline -B

# Copy source and build the JAR
COPY src ./src
RUN mvn clean package -DskipTests -B

# ---- Stage 2: Run ----
FROM eclipse-temurin:25-jre-alpine

WORKDIR /app

# Create a non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copy the built JAR from the build stage
COPY --from=build /app/target/*.jar app.jar

# Switch to non-root user
USER appuser

EXPOSE 9000

# JVM tuning flags for containers
ENTRYPOINT ["java", "-XX:+UseContainerSupport", "-XX:MaxRAMPercentage=75.0", "-jar", "app.jar"]
