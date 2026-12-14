#!/bin/bash
# Entra no modem. QUEM RODA É A PESSOA (duplo clique); o Claude não roda este arquivo nem lê a senha.
# Antes: aba do modem aberta no Chrome, na tela de login, com o cursor no campo Password.
# A senha fica em ~/.modem-senha (fora do Git), na primeira linha.
set -u
# Registro sem a senha: só as etapas e o número do erro.
LOG="$(cd "$(dirname "$0")" && pwd -P)/relatorios/entrar.log"
mkdir -p "$(dirname "$LOG")"
echo "$(date '+%F %T') começou" >> "$LOG"
F="$HOME/.modem-senha"
if [ ! -s "$F" ]; then
  touch "$F"; chmod 600 "$F"; open -e "$F"
  echo "criou o arquivo da senha" >> "$LOG"
  echo "Escreva a senha na primeira linha, salve, feche e rode de novo."
  exit 0
fi
chmod 600 "$F"
# O AppleScript lê o arquivo sozinho: a senha não passa por argumento, tela nem área de transferência.
erro="$(osascript - "$F" 2>&1 <<'APPLESCRIPT'
on run argv
	set senha to paragraph 1 of (read (POSIX file (item 1 of argv)) as «class utf8»)
	set achou to false
	tell application "Google Chrome"
		repeat with w in windows
			set i to 0
			repeat with t in tabs of w
				set i to i + 1
				if URL of t starts with "https://192.168.0.1/" then
					set active tab index of w to i
					set index of w to 1
					set achou to true
					exit repeat
				end if
			end repeat
			if achou then exit repeat
		end repeat
		if not achou then error "Não achei a aba do modem no Chrome."
		activate
	end tell
	delay 1
	tell application "System Events"
		if name of first process whose frontmost is true is not "Google Chrome" then error "O Chrome não está na frente; não digitei nada."
		try
			keystroke senha
			key code 36
		on error number n
			error "O Mac não deixou digitar; veja Acessibilidade. Erro " & n
		end try
	end tell
end run
APPLESCRIPT
)"
if [ $? -eq 0 ]; then
  echo "digitou e apertou Enter" | tee -a "$LOG"
else
  # Se a mensagem contiver a senha por algum motivo, ela é apagada antes de gravar.
  senha="$(head -n1 "$F")"
  [ -n "$senha" ] && erro="${erro//"$senha"/***}"
  echo "falhou: $erro" | tee -a "$LOG"
fi
