# FROM maven:3.8-openjdk-17 AS build
FROM maven:3.9-eclipse-temurin-17 AS build

WORKDIR /app

# Copy pom.xml for dependency resolution
COPY pom.xml .

# Download dependencies
RUN mvn dependency:go-offline -B

# Copy source code
COPY src ./src

# Package the application
RUN mvn package -DskipTests

# Runtime stage
# FROM openjdk:17-slim
FROM eclipse-temurin:17-jre

WORKDIR /app

# Copy the jar file from the build stage
COPY --from=build /app/target/*.jar app.jar

# Expose the application port
EXPOSE 8080

# Keep your local development fallbacks, but add PORT=8080
ENV PORT=8080 \
    SPRING_DATA_MONGODB_HOST=mongodb \
    SPRING_DATA_MONGODB_PORT=27017 \
    SPRING_DATA_MONGODB_DATABASE=ims_db_1 \
    ALLOWED_ORIGINS=http://localhost:3000,http://frontend:3000

# Add this crucial line so Spring Boot automatically assigns Render's dynamic port
ENV SERVER_PORT=${PORT}

# Replace your CMD line with this to limit RAM usage to 300MB so Render's 512MB free tier doesn't crash
CMD ["java", "-Xmx300m", "-Xms200m", "-jar", "app.jar"]