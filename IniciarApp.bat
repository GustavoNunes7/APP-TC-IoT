@echo off
chcp 65001 >nul
setlocal EnableExtensions
title TechCampus Mobile - Windows
cd /d "%~dp0"

echo.
echo  ================================================
echo       TECHCAMPUS MOBILE - WINDOWS
echo  ================================================
echo.

where node >nul 2>nul
if errorlevel 1 (
  echo [ERRO] Node.js nao encontrado. Instale Node 22.13+, 24.3+ ou 26+.
  pause
  exit /b 1
)
where npm >nul 2>nul
if errorlevel 1 (
  echo [ERRO] npm nao encontrado.
  pause
  exit /b 1
)

node -e "const v=process.versions.node.split('.').map(Number); const ok=(v[0]===22&&v[1]>=13)||(v[0]===24&&v[1]>=3)||v[0]>=26; if(!ok){console.error('Node '+process.version+' nao atende ao projeto. Use Node 22.13+, 24.3+ ou 26+.');process.exit(1)}"
if errorlevel 1 goto erro

if not exist package.json (
  echo [ERRO] package.json nao encontrado. Execute na pasta raiz do APP-TC-IoT.
  pause
  exit /b 1
)

echo [INFO] Conferindo configuracao do Expo SDK 58...
node -e "const fs=require('fs'); const p=JSON.parse(fs.readFileSync('package.json','utf8')); let clean=!(String(p.dependencies?.expo||'').includes('58')&&String(p.devDependencies?.['babel-preset-expo']||'').includes('58')); p.dependencies={...p.dependencies,'@expo/metro-runtime':'~58.0.17','expo':'^58.1.0','expo-constants':'~58.0.16','expo-linking':'~58.0.17','expo-router':'~58.0.33','expo-status-bar':'~58.0.5','react':'19.3.0','react-dom':'19.3.0','react-native':'0.88.1'}; p.devDependencies={...p.devDependencies,'babel-preset-expo':'~58.0.0'}; fs.writeFileSync('package.json',JSON.stringify(p,null,2)+'\n'); fs.writeFileSync('.sdk58-clean-required',clean?'yes':'no');"
if errorlevel 1 goto erro

set CLEAN_REQUIRED=no
if exist .sdk58-clean-required (
  set /p CLEAN_REQUIRED=<.sdk58-clean-required
  del .sdk58-clean-required
)
if "%CLEAN_REQUIRED%"=="yes" (
  echo [INFO] SDK antigo detectado. Preparando instalacao limpa...
  if exist node_modules rmdir /s /q node_modules
  if exist package-lock.json del /q package-lock.json
)

echo.
set NEEDS_INSTALL=no
if not exist node_modules set NEEDS_INSTALL=yes
if not exist package-lock.json set NEEDS_INSTALL=yes
if exist node_modules if exist package-lock.json (
  node -e "const fs=require('fs');try{const p=JSON.parse(fs.readFileSync('package.json','utf8'));const l=JSON.parse(fs.readFileSync('package-lock.json','utf8'));const r=l.packages&&l.packages[''];if(!r||JSON.stringify(r.dependencies||{})!==JSON.stringify(p.dependencies||{})||JSON.stringify(r.devDependencies||{})!==JSON.stringify(p.devDependencies||{}))process.exit(1)}catch(e){process.exit(1)}"
  if errorlevel 1 set NEEDS_INSTALL=yes
  if "%NEEDS_INSTALL%"=="no" (
    call npm ls --depth=0 >nul 2>nul
    if errorlevel 1 set NEEDS_INSTALL=yes
  )
)

if "%NEEDS_INSTALL%"=="yes" (
  echo [INFO] Dependencias ausentes ou alteradas. Instalando...
  call npm install
  if errorlevel 1 goto erro
) else (
  echo [OK] Dependencias ja instaladas e atualizadas. Pulando npm install.
)

echo.
echo [INFO] Conferindo compatibilidade do Expo...
call npx expo install --check
if errorlevel 1 goto erro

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
powershell -NoProfile -Command "try { $r=Invoke-WebRequest -UseBasicParsing -TimeoutSec 4 '%EXPO_PUBLIC_API_URL%/api/saude'; Write-Host '[OK] Backend respondeu.' } catch { Write-Host '[AVISO] Backend nao respondeu. Confira se o TechCampus esta iniciado e usa a porta 3022.' }"

echo.
echo [INFO] Iniciando Expo em modo LAN...
echo [INFO] Mantenha esta janela aberta e escaneie o QR Code no Expo Go compativel com SDK 58.
echo.
call npx expo start --lan --clear
echo.
echo [INFO] Servidor Expo encerrado.
pause
endlocal
exit /b 0

:erro
echo.
echo [ERRO] Falha durante a instalacao ou verificacao. Confira a mensagem acima.
pause
exit /b 1
