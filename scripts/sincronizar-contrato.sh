#!/bin/bash
# Copia o contrato do feiragado-back para o app e regenera o cliente.
# Uso: scripts/sincronizar-contrato.sh [--so-copiar]
# CONTRATO_REF escolhe a referência do git no back (padrão: main).
set -euo pipefail

app="$(cd "$(dirname "$0")/.." && pwd)"
back="${CONTRATO_BACK:-$app/../feiragado-back}"
ref="${CONTRATO_REF:-main}"
destino="$app/FeiraGado/Recursos"
temporario="$(mktemp -d)"
trap 'rm -rf "$temporario"' EXIT

git -C "$back" show "$ref:api/openapi.yaml" > "$temporario/openapi.yaml"
git -C "$back" archive "$ref" api/sdui | tar -x -C "$temporario"

mkdir -p "$destino"
rm -rf "$destino/sdui"
mv "$temporario/api/sdui" "$destino/sdui"
mv "$temporario/openapi.yaml" "$destino/openapi.yaml"
echo "Contrato copiado de $ref ($(git -C "$back" rev-parse --short "$ref"))."

[[ "${1:-}" == "--so-copiar" ]] && exit 0

cd "$app"
xcodegen generate --quiet
xcodebuild build -quiet -project FeiraGado.xcodeproj -scheme FeiraGado-Mock \
  -destination 'generic/platform=iOS Simulator' -skipPackagePluginValidation
echo "Cliente regenerado."
