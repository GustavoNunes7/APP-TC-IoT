@echo off
chcp 65001 >nul
setlocal EnableExtensions
title TechCampus Mobile - Inicializador
cd /d "%~dp0"

echo.
echo  ================================================
echo       TECHCAMPUS MOBILE - INICIALIZADOR
echo  ================================================
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo [ERRO] Node.js nao encontrado.
  echo Instale Node 22.13+, 24.3+ ou 26+ para o Expo SDK 58.
  pause
  exit /b 1
)
where npm >nul 2>nul
if errorlevel 1 (
  echo [ERRO] npm nao encontrado.
  pause
  exit /b 1
)

node -e "const v=process.versions.node.split('.').map(Number); const ok=(v[0]===22&&v[1]>=13)||(v[0]===24&&v[1]>=3)||v[0]>=26; if(!ok){console.error('Node '+process.version+' nao atende ao Expo SDK 58. Use Node 22.13+, 24.3+ ou 26+.');process.exit(1)}"
if errorlevel 1 (
  pause
  exit /b 1
)

if not exist package.json (
  echo [ERRO] package.json nao encontrado. Execute na pasta raiz do APP-TC-IoT.
  pause
  exit /b 1
)

for /f "delims=" %%V in ('node -p "require('./package.json').dependencies?.expo || require('./package.json').devDependencies?.expo || ''"') do set EXPO_DEP=%%V
echo [INFO] Dependencia Expo declarada: %EXPO_DEP%
echo %EXPO_DEP% | findstr "58" >nul
if errorlevel 1 (
  echo.
  echo [ATENCAO] Este projeto ainda nao declara Expo SDK 58.
  echo A atualizacao pode alterar dependencias e package-lock.json.
  choice /C SN /N /M "Deseja alinhar o projeto ao SDK 58 agora? [S/N] "
  if errorlevel 2 (
    echo [CANCELADO] Atualize o projeto para SDK 58 antes de iniciar no Expo Go SDK 58.
    pause
    exit /b 1
  )
  echo [INFO] Atualizando Expo e dependencias compativeis...
  call npm install expo@^58.0.0
  if errorlevel 1 goto erro
  call npx expo install --fix
  if errorlevel 1 goto erro
)

if not exist node_modules (
  echo [INFO] Instalando dependencias do projeto...
  call npm install
  if errorlevel 1 goto erro
) else (
  echo [OK] Pasta node_modules encontrada.
)

echo.
echo [INFO] Identificando IP local do notebook...
for /f "delims=" %%I in ('powershell -NoProfile -Command "$c=Get-NetIPConfiguration ^| Where-Object {$_.IPv4DefaultGateway -and $_.IPv4Address} ^| Select-Object -First 1; if($c){$c.IPv4Address[0].IPAddress}"') do set LOCAL_IP=%%I
if not defined LOCAL_IP set /p LOCAL_IP=Digite o IPv4 do notebook:
if not defined LOCAL_IP (
  echo [ERRO] Nao foi possivel identificar o IP.
  pause
  exit /b 1
)

set "EXPO_PUBLIC_API_URL=http://%LOCAL_IP%:3022"
echo [OK] API configurada nesta sessao: %EXPO_PUBLIC_API_URL%

echo.
echo [INFO] Verificando backend TechCampus...
powershell -NoProfile -Command "try { $r=Invoke-WebRequest -UseBasicParsing -TimeoutSec 4 '%EXPO_PUBLIC_API_URL%/api/saude'; Write-Host '[OK] Backend respondeu:' $r.StatusCode } catch { Write-Host '[AVISO] Backend ainda nao respondeu. Inicie o TechCampus na porta 3022.' }"

echo.
echo [INFO] Conferindo dependencias Expo...
call npx expo install --check
if errorlevel 1 echo [AVISO] Confira os avisos de compatibilidade acima.

echo.
echo [INFO] Iniciando Expo em modo LAN...
echo [INFO] Mantenha esta janela aberta e escaneie o QR Code com o Expo Go SDK 58.
echo.
call npx expo start --lan --clear
echo.
echo [INFO] Servidor Expo encerrado.
pause
endlocal
exit /b 0

:erro
echo.
echo [ERRO] Falha durante a instalacao ou atualizacao. Confira a mensagem acima.
pause
exit /b 1
