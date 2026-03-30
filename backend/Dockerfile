FROM eclipse-temurin:21-jdk AS build

WORKDIR /app

# Install GnuCOBOL
RUN apt-get update && apt-get install -y gnucobol && rm -rf /var/lib/apt/lists/*

# Compile COBOL
COPY cobol/ cobol/
RUN cd cobol && cobc -x -free -o calcul-financier calcul-financier.cob

# Build Spring Boot
COPY backend/pom.xml backend/mvnw backend/
COPY backend/.mvn backend/.mvn
RUN cd backend && chmod +x mvnw && ./mvnw dependency:go-offline -B

COPY backend/src backend/src
RUN cd backend && ./mvnw package -DskipTests -B

FROM eclipse-temurin:21-jre

RUN apt-get update && apt-get install -y libcob4 && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=build /app/backend/target/*.jar app.jar
COPY --from=build /app/cobol/calcul-financier cobol/calcul-financier

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
