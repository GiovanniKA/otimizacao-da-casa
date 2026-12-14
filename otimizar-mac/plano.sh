#!/bin/bash
# Fila de ações planejadas: cada uma pode ser cancelada antes de rodar.
# Uso: plano.sh novo "título" comando... | rodar ID | cancelar ID | listar
set -u
BASE="${PAINEL_DIR:-$HOME/.claude/painel}"
mkdir -p "$BASE/plano"
registra() { printf '%s\t%s\t%s\n' "$(date '+%F %T')" "$1" "$2" >> "$BASE/registro.log"; }

acao="${1:-listar}"; [ $# -gt 0 ] && shift
case "$acao" in
  novo)
    titulo="$1"; shift
    [ $# -gt 0 ] || { echo "falta o comando" >&2; exit 2; }
    id="$(date +%H%M%S)-$$"
    { echo "# $titulo"; printf '%q ' "$@"; echo; } > "$BASE/plano/$id"
    registra planejada "$titulo"; echo "$id" ;;
  rodar|cancelar)
    f="$BASE/plano/$(basename "${1:?falta o ID}")"
    [ -f "$f" ] || { echo "não existe ou foi cancelada: $1" >&2; exit 1; }
    titulo="$(head -1 "$f" | cut -c3-)"
    if [ "$acao" = cancelar ]; then rm "$f"; registra cancelada "$titulo"
    else
      tmp="$(mktemp)"; mv "$f" "$tmp"
      registra iniciada "$titulo"; bash "$tmp"; r=$?
      registra "terminou($r)" "$titulo"; rm "$tmp"; exit $r
    fi ;;
  listar)
    for f in "$BASE"/plano/*; do [ -f "$f" ] && echo "$(basename "$f")	$(head -1 "$f" | cut -c3-)"; done; true ;;
  *) echo "uso: $0 novo|rodar|cancelar|listar" >&2; exit 2 ;;
esac
