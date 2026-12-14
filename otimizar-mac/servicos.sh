#!/bin/bash
# Impede que programas abram serviços sozinhos, e religa quando precisar.
# Uso: servicos.sh estado|desligar|ligar adobe|autodesk|epson|epic|steam|java|microsoft|coletor|todos
# Os serviços de /Library/LaunchDaemons são do sistema: só mudam com sudo.
# SECO=1 mostra os comandos sem rodar. Tudo aqui tem volta.
set -u
acao="${1:-}" grupo="${2:-}"
case "$acao" in estado|desligar|ligar) ;; *) acao="" ;; esac
case "$grupo" in adobe|autodesk|epson|epic|steam|java|microsoft|coletor) grupos="$grupo" ;; todos) grupos="adobe autodesk epson epic steam java microsoft coletor" ;; *) grupos="" ;; esac
[ -n "$acao" ] && [ -n "$grupos" ] || { echo "uso: $0 estado|desligar|ligar adobe|autodesk|epson|epic|steam|java|microsoft|coletor|todos" >&2; exit 2; }

ID="${USUARIO_UID:-${SUDO_UID:-$(id -u)}}"
roda() { if [ "${SECO:-}" ]; then echo "$*"; else "$@" 2>/dev/null; fi; }

BASE="${PAINEL_DIR:-$HOME/.claude/painel}"
if [ "$acao" != estado ] && [ -z "${SECO:-}" ] && [ "$(id -u)" != 0 ]; then
  mkdir -p "$BASE"; printf '%s\t%s\t%s\n' "$(date '+%F %T')" "$acao" "serviços: $grupo" >> "$BASE/registro.log"
fi

for g in $grupos; do
  case "$g" in epic) marca=epicgames ;; steam) marca=valvesoftware ;; java) marca=oracle ;; coletor) marca=minhascartinhas ;; *) marca="$g" ;; esac
  for f in "$HOME"/Library/LaunchAgents/com."$marca".*.plist /Library/LaunchAgents/com."$marca".*.plist /Library/LaunchDaemons/com."$marca".*.plist; do
    [ -e "$f" ] || continue
    nome="$(plutil -extract Label raw "$f")"
    case "$f" in /Library/LaunchDaemons/*) dom=system ;; *) dom="gui/$ID" ;; esac
    if [ "$acao" = estado ]; then
      rodando=parado; launchctl print "$dom/$nome" 2>/dev/null | grep -q 'state = running' && rodando=RODANDO
      auto=permitido; launchctl print-disabled "$dom" 2>/dev/null | grep -qF "\"$nome\" => disabled" && auto=bloqueado
      echo "$rodando  $auto  $nome"
    elif [ "$dom" = system ] && [ "$(id -u)" != 0 ] && [ -z "${SECO:-}" ]; then
      echo "precisa de sudo: $nome"
    elif [ "$acao" = desligar ]; then
      roda launchctl disable "$dom/$nome" && echo "bloqueado: $nome"
      roda launchctl bootout "$dom/$nome" || true
    else
      roda launchctl enable "$dom/$nome" && echo "liberado: $nome"
      roda launchctl bootstrap "$dom" "$f" || true
    fi
  done
  # A Steam registra um serviço sem arquivo próprio, que fica vivo com ela fechada.
  if [ "$g" = steam ] && [ "$acao" != estado ] && [ "$(id -u)" != 0 ]; then
    if [ "$acao" = desligar ]; then
      roda launchctl disable "gui/$ID/com.valvesoftware.steam.ipctool" && echo "bloqueado: com.valvesoftware.steam.ipctool"
      roda launchctl bootout "gui/$ID/com.valvesoftware.steam.ipctool" || true
    else
      roda launchctl enable "gui/$ID/com.valvesoftware.steam.ipctool" && echo "liberado: com.valvesoftware.steam.ipctool"
    fi
  fi
  # Extensão da Adobe dentro do Finder.
  if [ "$g" = adobe ] && [ "$acao" != estado ] && [ "$(id -u)" != 0 ]; then
    modo=use; [ "$acao" = desligar ] && modo=ignore
    roda pluginkit -e "$modo" -i com.adobe.accmac.ACCFinderSync
    [ "$acao" = desligar ] && { roda pkill -x ACCFinderSync || true; }
  fi
done
