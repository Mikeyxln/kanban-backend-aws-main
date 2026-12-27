# ---------- Etapa 1: compilar con Maven ----------
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /workspace
COPY pom.xml ./
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B -DskipTests package

# ---------- Etapa 2: imagen liviana solo con el JRE ----------
FROM eclipse-temurin:21-jre-jammy
WORKDIR /app
RUN groupadd --system app && useradd --system --gid app app \
    && mkdir /app/logs && chown app:app /app/logs
COPY --from=build --chown=app:app /workspace/target/kanban-backend-*.jar app.jar
USER app
# El backend escucha en 8083 (server.port en application.yml)
EXPOSE 8083
# Memoria de Java pensada para un servidor chico (EC2 t3.micro, 1 GB). Se puede cambiar con -e JAVA_TOOL_OPTIONS=...
ENV JAVA_TOOL_OPTIONS="-Xms64m -Xmx256m -XX:MaxMetaspaceSize=128m -Xss512k -XX:+UseSerialGC"
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
