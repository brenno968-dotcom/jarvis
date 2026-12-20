#!/usr/bin/env bash
# Trava de senhas (item 4484): o repositório é público. Procura chave, senha ou token em todos os commits baixados e reprova se achar.
# Roda dentro de "npm run lint", que o CI já chama. Valores inventados dos testes: .gitleaks.toml.
set -euo pipefail
cd "$(dirname "$0")/.."
V=8.30.1
SOMA=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
PASTA="${XDG_CACHE_HOME:-$HOME/.cache}/gitleaks-$V"
if [ ! -x "$PASTA/gitleaks" ]; then
  [ "$(uname -s)-$(uname -m)" = Linux-x86_64 ] || { echo "Trava de senhas: instale o gitleaks $V em $PASTA/gitleaks (baixo sozinho só em Linux x64)." >&2; exit 1; }
  mkdir -p "$PASTA"; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
  curl -fsSL "https://github.com/gitleaks/gitleaks/releases/download/v$V/gitleaks_${V}_linux_x64.tar.gz" -o "$T/g.tgz"
  echo "$SOMA  $T/g.tgz" | sha256sum -c --quiet -
  tar -xzf "$T/g.tgz" -C "$PASTA" gitleaks
fi
"$PASTA/gitleaks" git . --no-banner --redact --verbose || { echo "Senha ou chave no código. De verdade: troque no serviço e tire daqui. Inventada: acrescente em .gitleaks.toml." >&2; exit 1; }
