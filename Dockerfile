# ============================
# Stage 1: Build the JAR
# ============================
FROM maven:3.9.6-amazoncorretto-17 AS build

WORKDIR /app

# Copy pom.xml and download dependencies (cache layer)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copy source code
COPY src ./src

# Build Spring Boot JAR (skip tests for speed)
RUN mvn clean package -DskipTests

# ============================
# Stage 2: Run the JAR
# ============================
FROM amazoncorretto:17-alpine

WORKDIR /app

# Copy the JAR from build stage
COPY --from=build /app/target/*.jar app.jar

# Expose Spring Boot default port
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "app.jar"]
