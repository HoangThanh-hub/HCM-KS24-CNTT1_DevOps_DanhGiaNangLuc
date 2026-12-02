FROM gradle:8.10.2-jdk17 AS build

WORKDIR /workspace
COPY . .
RUN sed -i 's/\r$//' gradlew && \
    chmod +x gradlew && \
    ./gradlew --no-daemon bootJar

FROM bellsoft/liberica-runtime-container:jre-17-slim-musl

ARG APP_VERSION=dev
ENV APP_VERSION=${APP_VERSION}

WORKDIR /app
COPY --from=build --chown=1001:1001 /workspace/build/libs/shoplite.jar ./shoplite.jar
USER 1001:1001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "shoplite.jar"]
