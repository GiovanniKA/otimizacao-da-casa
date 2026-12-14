#!/bin/bash
# Roda medir.sh numa conta falsa: confere o relatório e que nada foi alterado.
set -eu
DIR="$(cd "$(dirname "$0")" && pwd -P)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
CONTA="$TMP/conta"
mkdir -p "$CONTA/Downloads" "$CONTA/projeto com espaco/node_modules" "$CONTA/.Trash"
dd if=/dev/zero of="$CONTA/projeto com espaco/node_modules/a" bs=1024 count=2048 2>/dev/null
touch -t 202001010000 "$CONTA/Downloads/antigo.zip"

foto() { find "$CONTA" -exec stat -f '%N %z %m' {} + | sort; }
antes="$(foto)"
HOME="$CONTA" bash "$DIR/medir.sh" "$TMP/r.txt" >/dev/null
[ "$antes" = "$(foto)" ] || { echo "FALHOU: algo foi alterado"; exit 1; }

for t in "== Disco" "projeto com espaco/node_modules" "TOTAL (1 itens)" "== Bateria"; do
  grep -qF "$t" "$TMP/r.txt" || { echo "FALHOU: faltou '$t'"; exit 1; }
done
echo "OK"

# servicos.sh em modo seco: só mostra, nunca muda nada.
SECO=1 bash "$DIR/servicos.sh" desligar todos >/dev/null
if bash "$DIR/servicos.sh" apagar todos >/dev/null 2>&1; then echo "FALHOU: aceitou ação inválida"; exit 1; fi
echo "OK servicos"

# plano.sh: ação cancelada não roda; ação mantida roda uma vez.
export PAINEL_DIR="$TMP/painel"
a="$(bash "$DIR/plano.sh" novo "vai ser cancelada" touch "$TMP/nao")"
b="$(bash "$DIR/plano.sh" novo "vai rodar" touch "$TMP/com espaco")"
bash "$DIR/plano.sh" cancelar "$a"
if bash "$DIR/plano.sh" rodar "$a" 2>/dev/null; then echo "FALHOU: rodou cancelada"; exit 1; fi
bash "$DIR/plano.sh" rodar "$b"
[ -f "$TMP/com espaco" ] && [ ! -e "$TMP/nao" ] || { echo "FALHOU: plano"; exit 1; }
echo "OK plano"

# limpar.sh sem --aplicar não mexe em nada.
mkdir -p "$CONTA/Library/Caches/pip"; : > "$CONTA/Library/Caches/pip/x"
HOME="$CONTA" bash "$DIR/limpar.sh" | grep -q "iria para a Lixeira" && [ -f "$CONTA/Library/Caches/pip/x" ] || { echo "FALHOU: limpar"; exit 1; }
echo "OK limpar"

printf 'a=1\n' > "$TMP/1"; printf 'a=3\n' > "$TMP/2"
bash "$DIR/foto.sh" comparar "$TMP/1" "$TMP/2" | grep -q '+2.0' || { echo "FALHOU: comparar"; exit 1; }
echo "OK foto"

# analisar.py acha cópias iguais e ignora arquivos só do mesmo tamanho.
R="$TMP/analise"; mkdir -p "$R/a" "$R/b"
dd if=/dev/urandom of="$R/a/um" bs=1024 count=1500 2>/dev/null; cp "$R/a/um" "$R/b/dois"
dd if=/dev/urandom of="$R/b/outro" bs=1024 count=1500 2>/dev/null
rel="$(RELATORIOS="$TMP/rel" python3 "$DIR/analisar.py" "$R")"
grep -q "1 grupos" "$rel" && grep -q "2 x 1 MB" "$rel" && ! grep -q "/outro" "$rel" || { echo "FALHOU: analisar"; exit 1; }
echo "OK analisar"
