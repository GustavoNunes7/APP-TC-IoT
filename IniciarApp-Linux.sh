#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

trap 'echo; echo "[ERRO] O inicializador encontrou uma falha. Confira a mensagem acima."; read -r -p "Pressione Enter para fechar..."' ERR

echo
echo "================================================"
echo "          TECHCAMPUS MOBILE - LINUX"
echo "================================================"
echo

if ! command -v node >/dev/null 2>&1; then
  echo "[ERRO] Node.js nao encontrado. Instale Node 22.13+, 24.3+ ou 26+."
  exit 1
fi
if ! command -v npm >/dev/null 2>&1; then
  echo "[ERRO] npm nao encontrado."
  exit 1
fi

node -e 'const v=process.versions.node.split(".").map(Number); const ok=(v[0]===22&&v[1]>=13)||(v[0]===24&&v[1]>=3)||v[0]>=26; if(!ok){console.error("Node "+process.version+" nao atende ao projeto. Use Node 22.13+, 24.3+ ou 26+.");process.exit(1)}'

if [[ ! -f package.json ]]; then
  echo "[ERRO] package.json nao encontrado. Execute na pasta raiz do APP-TC-IoT."
  exit 1
fi

echo "[INFO] Conferindo configuracao do Expo SDK 58..."
NEEDS_CLEAN=0
if ! node -e 'const p=require("./package.json"); if(!String(p.dependencies?.expo||"").includes("58") || !String(p.devDependencies?.["babel-preset-expo"]||"").includes("58")) process.exit(1)'; then
  NEEDS_CLEAN=1
fi

# Mantem todas as dependencias principais alinhadas ao SDK 58.
node <<'NODE'
const fs = require("fs");
const p = JSON.parse(fs.readFileSync("package.json", "utf8"));
p.dependencies = {
  ...p.dependencies,
  "@expo/metro-runtime": "~58.0.17",
  "expo": "^58.1.0",
  "expo-constants": "~58.0.16",
  "expo-linking": "~58.0.17",
  "expo-router": "~58.0.33",
  "expo-status-bar": "~58.0.5",
  "react": "19.3.0",
  "react-dom": "19.3.0",
  "react-native": "0.88.1"
};
p.devDependencies = {
  ...p.devDependencies,
  "babel-preset-expo": "~58.0.0"
};
fs.writeFileSync("package.json", JSON.stringify(p, null, 2) + "\n");
NODE

if [[ "$NEEDS_CLEAN" -eq 1 ]]; then
  echo "[INFO] SDK antigo detectado. Preparando instalacao limpa..."
  rm -rf node_modules package-lock.json
fi

echo
NEEDS_INSTALL=0
if [[ ! -d node_modules || ! -f package-lock.json ]]; then
  NEEDS_INSTALL=1
else
  # Confere se o lockfile corresponde ao package.json e se as dependencias estao instaladas.
  node <<'CHECK_DEPS' || NEEDS_INSTALL=1
const fs = require("fs");
try {
  const p = JSON.parse(fs.readFileSync("package.json", "utf8"));
  const l = JSON.parse(fs.readFileSync("package-lock.json", "utf8"));
  const root = l.packages && l.packages[""];
  if (!root ||
      JSON.stringify(root.dependencies || {}) !== JSON.stringify(p.dependencies || {}) ||
      JSON.stringify(root.devDependencies || {}) !== JSON.stringify(p.devDependencies || {})) {
    process.exit(1);
  }
} catch (_) { process.exit(1); }
CHECK_DEPS
  npm ls --depth=0 >/dev/null 2>&1 || NEEDS_INSTALL=1
fi

if [[ "$NEEDS_INSTALL" -eq 1 ]]; then
  echo "[INFO] Dependencias ausentes ou alteradas. Instalando..."
  npm install
else
  echo "[OK] Dependencias ja instaladas e atualizadas. Pulando npm install."
fi

echo
echo "[INFO] Conferindo compatibilidade do Expo..."
npx expo install --check

echo
echo "[INFO] Identificando IP local do notebook..."
LOCAL_IP="$(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src"){print $(i+1); exit}}')"
if [[ -z "$LOCAL_IP" ]] && command -v hostname >/dev/null 2>&1; then
  LOCAL_IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
fi
if [[ -z "$LOCAL_IP" ]]; then
  read -r -p "Digite o IPv4 do notebook: " LOCAL_IP
fi
if [[ -z "$LOCAL_IP" ]]; then
  echo "[ERRO] Nao foi possivel identificar o IP."
  exit 1
fi

export EXPO_PUBLIC_API_URL="http://$LOCAL_IP:3022"
echo "[OK] API configurada nesta sessao: $EXPO_PUBLIC_API_URL"

echo
echo "[INFO] Verificando backend TechCampus..."
if command -v curl >/dev/null 2>&1 && curl --silent --show-error --max-time 4 "$EXPO_PUBLIC_API_URL/api/saude" >/dev/null; then
  echo "[OK] Backend respondeu."
else
  echo "[AVISO] Backend nao respondeu em $EXPO_PUBLIC_API_URL."
  echo "[AVISO] Confira se o TechCampus esta iniciado e usa a porta 3022."
fi

echo
echo "[INFO] Iniciando Expo em modo LAN..."
echo "[INFO] Mantenha este terminal aberto e escaneie o QR Code no Expo Go compativel com SDK 58."
echo
npx expo start --lan --clear
