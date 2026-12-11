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
FROM eclipse-temurin:17-jre
WORKDIR /app

# Copy the jar file from the build stage
COPY --from=build /app/target/*.jar app.jar

# Expose the application port
EXPOSE 8080

# Fallbacks for local environment variables
ENV PORT=8080 \
    SPRING_DATA_MONGODB_HOST=localhost \
    SPRING_DATA_MONGODB_PORT=27017 \
    SPRING_DATA_MONGODB_DATABASE=ims_db_1 \
    ALLOWED_ORIGINS=http://localhost:3000

# Bind Spring Boot directly to Render's assigned port variable
ENV SERVER_PORT=${PORT}

# Run the app limiting RAM to prevent Out-Of-Memory container termination
CMD ["java", "-Xmx300m", "-Xms200m", "-jar", "app.jar"]
