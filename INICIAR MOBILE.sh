#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")"

trap 'echo; echo "[ERRO] O inicializador encontrou uma falha. Confira a mensagem acima."; read -r -p "Pressione Enter para fechar..."' ERR

echo
echo "================================================"
echo "      TECHCAMPUS MOBILE - INICIALIZADOR"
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

node -e 'const v=process.versions.node.split(".").map(Number); const ok=(v[0]===22&&v[1]>=13)||(v[0]===24&&v[1]>=3)||v[0]>=26; if(!ok){console.error("Node "+process.version+" nao atende ao Expo SDK 58. Use Node 22.13+, 24.3+ ou 26+.");process.exit(1)}'

if [[ ! -f package.json ]]; then
  echo "[ERRO] package.json nao encontrado. Execute na pasta raiz do APP-TC-IoT."
  exit 1
fi

EXPO_DEP="$(node -p "require('./package.json').dependencies?.expo || require('./package.json').devDependencies?.expo || ''")"
echo "[INFO] Dependencia Expo declarada: $EXPO_DEP"

if [[ "$EXPO_DEP" != *58* ]]; then
  echo
  echo "[ATENCAO] Este projeto ainda nao declara Expo SDK 58."
  echo "A atualizacao pode alterar dependencias e package-lock.json."
  read -r -p "Deseja alinhar o projeto ao SDK 58 agora? [s/N] " ANSWER
  if [[ ! "$ANSWER" =~ ^[sS]$ ]]; then
    echo "[CANCELADO] Atualize o projeto para SDK 58 antes de iniciar no Expo Go SDK 58."
    exit 1
  fi
  echo "[INFO] Atualizando Expo e dependencias compativeis..."
  npm install 'expo@^58.0.0'
  npx expo install --fix
fi

if [[ ! -d node_modules ]]; then
  echo "[INFO] Instalando dependencias do projeto..."
  npm install
else
  echo "[OK] Pasta node_modules encontrada."
fi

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
  echo "[OK] Backend respondeu em $EXPO_PUBLIC_API_URL."
else
  echo "[AVISO] Backend ainda nao respondeu. Inicie o TechCampus na porta 3022."
fi

echo
echo "[INFO] Conferindo dependencias Expo..."
npx expo install --check || echo "[AVISO] Confira os avisos de compatibilidade acima."

echo
echo "[INFO] Iniciando Expo em modo LAN..."
echo "[INFO] Mantenha este terminal aberto e escaneie o QR Code com o Expo Go SDK 58."
echo
npx expo start --lan --clear
