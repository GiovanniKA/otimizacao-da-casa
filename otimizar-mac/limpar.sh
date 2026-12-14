#!/bin/bash
# Limpa só caches que se refazem. Sem --aplicar, apenas mostra o que faria.
# Vai para a Lixeira: o espaço é liberado quando ela for esvaziada.
set -u
BASE="${PAINEL_DIR:-$HOME/.claude/painel}"
aplicar=""; [ "${1:-}" = --aplicar ] && aplicar=1
for p in "$HOME/Library/Caches/pip" "$HOME/.npm/_cacache" "$HOME/Library/Caches/Homebrew" \
         "$HOME/Library/Caches/node-gyp" "$HOME/Library/Developer/Xcode/DerivedData"; do
  [ -e "$p" ] || continue
  t="$(du -sk "$p" 2>/dev/null | awk '{ printf "%.0f MB", $1/1024 }')"
  if [ -z "$aplicar" ]; then echo "iria para a Lixeira: $t  $p"
  elif /usr/bin/trash "$p"; then
    echo "na Lixeira: $t  $p"
    mkdir -p "$BASE"; printf '%s\tlixeira\t%s %s\n' "$(date '+%F %T')" "$t" "$p" >> "$BASE/registro.log"
  else echo "não consegui: $p"
  fi
done
