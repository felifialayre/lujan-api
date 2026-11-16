#!/bin/sh
# Verifica que el ambiente desplegado responda la version esperada.
set -eu

ENVIRONMENT="${1:?Falta el ambiente (test o prod)}"
VERSION="${2:?Falta la version esperada}"
TARGET_URL="https://api.9521.com.ar/lujan-${ENVIRONMENT}/version"

INTENTOS=13
ESPERA=20

i=1
while [ "$i" -le "$INTENTOS" ]; do
  echo "Smoke test $i/$INTENTOS ($TARGET_URL esperando $VERSION)..."
  if curl -fsS --max-time 10 "$TARGET_URL" | grep -Eq "\"version\" *: *\"$VERSION\""; then
    echo "Test:OK"
    exit 0
  fi
  i=$((i + 1))
  if [ "$i" -le "$INTENTOS" ]; then
    sleep "$ESPERA"
  fi
done

echo "Test:FAIL"
exit 1
