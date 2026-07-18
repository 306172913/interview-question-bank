@REM Maven Wrapper for Windows
@REM Auto-downloads Maven if not already present

@echo off
setlocal enabledelayedexpansion

set "MAVEN_HOME=%USERPROFILE%\.m2\wrapper\dists\apache-maven-3.9.6\bin"
if exist "%MAVEN_HOME%\mvn.cmd" goto :run

echo Maven not found, downloading wrapper...
set "MVNW_REPOURL=https://repo.maven.apache.org/maven2/org/apache/maven/wrapper/maven-wrapper/3.3.2"
set "MVNW_JAR=%USERPROFILE%\.m2\wrapper\maven-wrapper.jar"

if not exist "%MVNW_JAR%" (
    echo Downloading Maven Wrapper JAR...
    powershell -Command "Invoke-WebRequest -Uri '%MVNW_REPOURL%/maven-wrapper-3.3.2.jar' -OutFile '%MVNW_JAR%'"
)

set "MAVEN_DIST=%USERPROFILE%\.m2\wrapper\dists\apache-maven-3.9.6-bin.zip"
set "MAVEN_URL=https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/3.9.6/apache-maven-3.9.6-bin.zip"

if not exist "%MAVEN_DIST%" (
    echo Downloading Maven 3.9.6...
    powershell -Command "Invoke-WebRequest -Uri '%MAVEN_URL%' -OutFile '%MAVEN_DIST%'"
    powershell -Command "Expand-Archive -Path '%MAVEN_DIST%' -DestinationPath '%USERPROFILE%\.m2\wrapper\dists\apache-maven-3.9.6' -Force"
)

set "MAVEN_HOME=%USERPROFILE%\.m2\wrapper\dists\apache-maven-3.9.6\apache-maven-3.9.6"

:run
"%MAVEN_HOME%\bin\mvn.cmd" %*
