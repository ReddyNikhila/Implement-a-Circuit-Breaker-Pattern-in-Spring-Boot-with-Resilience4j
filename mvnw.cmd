@REM ----------------------------------------------------------------------------
@REM Licensed to the Apache Software Foundation (ASF) under one
@REM or more contributor license agreements.  See the NOTICE file
@REM distributed with this work for additional information
@REM regarding copyright ownership.  The ASF licenses this file
@REM to you under the Apache License, Version 2.0 (the
@REM "License"); you may not use this file except in compliance
@REM with the License.  You may obtain a copy of the License at
@REM
@REM    https://www.apache.org/licenses/LICENSE-2.0
@REM
@REM Unless required by applicable law or agreed to in writing,
@REM software distributed under the License is distributed on an
@REM "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
@REM KIND, either express or implied.  See the License for the
@REM specific language governing permissions and limitations
@REM under the License.
@REM ----------------------------------------------------------------------------

@REM Begin all REM://!sym!sym
@echo off

@REM Set the current directory to the location of this script
set WRAPPER_DIR=%~dp0

@REM Find project base dir
:findBaseDir
IF EXIST "%WRAPPER_DIR%\.mvn" goto baseDirFound
cd ..
IF "%WRAPPER_DIR%"=="%CD%" goto baseDirFound
set WRAPPER_DIR=%CD%
goto findBaseDir

:baseDirFound
set MAVEN_PROJECTBASEDIR=%WRAPPER_DIR%
cd "%MAVEN_PROJECTBASEDIR%"

@REM Find the wrapper properties
set WRAPPER_PROPERTIES="%MAVEN_PROJECTBASEDIR%\.mvn\wrapper\maven-wrapper.properties"

@REM Download maven-wrapper.jar if not present
set WRAPPER_JAR="%MAVEN_PROJECTBASEDIR%\.mvn\wrapper\maven-wrapper.jar"

IF EXIST %WRAPPER_JAR% goto runWrapper

@REM Download wrapper jar
set WRAPPER_URL=
for /f "usebackq tokens=1,2 delims==" %%A in (%WRAPPER_PROPERTIES%) do (
    if "%%A"=="wrapperUrl" set WRAPPER_URL=%%B
)

if "%WRAPPER_URL%"=="" (
    echo Error: Could not find wrapperUrl in %WRAPPER_PROPERTIES%
    goto error
)

echo Downloading Maven Wrapper from %WRAPPER_URL% ...
powershell -Command "& { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%WRAPPER_URL%' -OutFile %WRAPPER_JAR% }"
if ERRORLEVEL 1 goto downloadFailed

:runWrapper
@REM Find distribution URL
set MAVEN_DIST_URL=
for /f "usebackq tokens=1,2 delims==" %%A in (%WRAPPER_PROPERTIES%) do (
    if "%%A"=="distributionUrl" set MAVEN_DIST_URL=%%B
)

@REM Set local repo
if "%MAVEN_USER_HOME%"=="" set MAVEN_USER_HOME=%USERPROFILE%\.m2

@REM Check if Maven already downloaded
set MAVEN_HOME_DIR=%MAVEN_USER_HOME%\wrapper\dists

@REM Use the wrapper jar to run Maven
java %MAVEN_OPTS% -jar %WRAPPER_JAR% %*
goto end

:downloadFailed
echo Failed to download Maven Wrapper jar.
echo Falling back to direct Maven download...

@REM Direct download fallback
set MVN_VERSION=3.9.6
set MVN_ZIP=%MAVEN_USER_HOME%\wrapper\dists\apache-maven-%MVN_VERSION%-bin.zip
set MVN_DIR=%MAVEN_USER_HOME%\wrapper\dists\apache-maven-%MVN_VERSION%

if not exist "%MAVEN_USER_HOME%\wrapper\dists" mkdir "%MAVEN_USER_HOME%\wrapper\dists"

if not exist "%MVN_DIR%\bin\mvn.cmd" (
    echo Downloading Apache Maven %MVN_VERSION%...
    powershell -Command "& { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/%MVN_VERSION%/apache-maven-%MVN_VERSION%-bin.zip' -OutFile '%MVN_ZIP%' }"
    if ERRORLEVEL 1 goto error
    echo Extracting Maven...
    powershell -Command "& { Expand-Archive -Path '%MVN_ZIP%' -DestinationPath '%MAVEN_USER_HOME%\wrapper\dists' -Force }"
    if ERRORLEVEL 1 goto error
)

"%MVN_DIR%\bin\mvn.cmd" %*
goto end

:error
echo.
echo ERROR: Could not install Maven.
exit /b 1

:end
