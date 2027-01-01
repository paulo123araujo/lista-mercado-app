#!/usr/bin/env bash
# Cria a chave que assina o flavor prod e o android/key.properties que o
# build lê. Uso: make chave (uma vez só; ver docs/arquitetura.md).
# Guarde cópia da chave e da senha: sem elas não dá para atualizar o app.
set -euo pipefail

chave="${CHAVE:-$HOME/.android/lista-mercado.jks}"
propriedades="android/key.properties"

for arquivo in "$chave" "$propriedades"; do
  if [ -e "$arquivo" ]; then
    echo "$arquivo já existe; nada foi alterado." >&2
    exit 1
  fi
done

read -rsp "Senha da chave (mínimo 6 caracteres, sem acento): " SENHA; echo
read -rsp "Repita a senha: " repetida; echo
if [ "$SENHA" != "$repetida" ] || [ "${#SENHA}" -lt 6 ]; then
  echo "As senhas não conferem ou são curtas demais." >&2
  exit 1
fi
if printf '%s' "$SENHA" | LC_ALL=C grep -q '[^ -~]'; then
  echo "Use só letras sem acento, números e símbolos comuns." >&2
  exit 1
fi
export SENHA # pelo ambiente: não aparece na lista de processos

umask 077
mkdir -p "$(dirname "$chave")"
keytool -genkeypair -keystore "$chave" -storetype PKCS12 \
  -alias lista-mercado -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=Lista de Mercado" -storepass:env SENHA

# no formato .properties, a barra invertida precisa ser dobrada
escapada="${SENHA//\\/\\\\}"
printf '%s\n' "storeFile=$chave" "keyAlias=lista-mercado" \
  "storePassword=$escapada" "keyPassword=$escapada" > "$propriedades"

echo "Chave em $chave e dados em $propriedades (fora do git)."
echo "Faça uma cópia de segurança da chave e da senha."
