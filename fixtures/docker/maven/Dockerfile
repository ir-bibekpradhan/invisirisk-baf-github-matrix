FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY fixtures/maven/pom.xml ./
ARG PSE_PROXY
RUN mvn -B -ntp dependency:go-offline package

FROM eclipse-temurin:17.0.13_11-jre
CMD ["java", "-version"]
