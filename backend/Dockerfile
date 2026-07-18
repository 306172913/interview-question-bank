# =============================================
# 面试题库学习系统 - 后端 Dockerfile (多阶段构建)
# =============================================

# Stage 1: Maven 构建
FROM maven:3.9-eclipse-temurin-17-alpine AS builder
WORKDIR /app

# 先复制 pom.xml 利用 Docker 缓存层下载依赖
COPY pom.xml .
RUN mvn dependency:go-offline -B -q || true

# 复制源码并构建
COPY src ./src
RUN mvn clean package -DskipTests -B -q

# Stage 2: 运行时
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

# 创建非 root 用户
RUN addgroup -g 1000 appgroup && \
    adduser -u 1000 -G appgroup -D appuser

# 从构建阶段复制 JAR
COPY --from=builder /app/target/*.jar app.jar

# 复制 JDK 源码目录（如有）
RUN mkdir -p /app/data/sources

USER appuser

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=60s --retries=3 \
    CMD wget -qO- http://localhost:8080/actuator/health || exit 1

ENTRYPOINT ["java", "-jar", "app.jar"]
