echo off

REM The docker containers needs a common network to be able to communicate with each other
docker network ls | findstr /r /c:"local-ai-network" >nul
IF ERRORLEVEL 1 (
    docker network create local-ai-network
) ELSE (
    echo The network local-ai-network already exists.
)

set /p nvidia_resent=Do you have an Nvidia GPU you want to use with Ollama (y/N)? 
if /i "%nvidia_resent%" EQU "Y" (
  echo Using Nvidia card in Ollama
  set COMPOSE_PART=-f docker-compose.yaml -f docker-compose-nvidia.yaml
) else (
  set COMPOSE_PART=

)

echo COMPOSE_PART = %COMPOSE_PART% 

REM Start in detached mode, ensuring the latest image is used & restarting container
echo Deploying Docker container...
docker-compose down
docker-compose pull
docker-compose %COMPOSE_PART% up -d --force-recreate --build

echo Ollama has been installed and is accessible on http://localhost:11434

REM --- MODEL INFO ---
echo Find and download models here: https://ollama.com/library
echo =======================================================
echo  RECOMMENDED MODELS INFO:
echo  1. granite3.1-dense:2b : Ultra-light, fast, 
echo     perfect for testing and simple agents.
echo  2. llava-phi3 : Vision model, capable of 
echo     analyzing images as well as text.
echo =======================================================
echo.

:custom_model
set "model_name="
set /p "custom_answer=Do you want to install a specific model (y/N)? "

if /i "%custom_answer%" NEQ "Y" goto end_script

set /p "model_name=Enter the exact Ollama model name (e.g., granite3.1-dense:2b): "
if "!model_name!" EQU "" goto custom_model

echo [INFO] Installing %model_name% in Ollama...
docker exec -it ollama ollama pull %model_name%

echo.
set /p "another=Do you want to install another model (y/N)? "
if /i "%another%" EQU "Y" goto custom_model

:end_script

echo Remember to copy the scripts/ollama.bat file to the windows folder if you want use the ollama command as usual even though it is running in Docker
