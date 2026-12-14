# otimizar-mac

Skill para otimizar espaço e desempenho do Mac. Faz parte do projeto
[otimizacao-base](https://github.com/GiovanniKA/otimizacao-base).

## Instalar
Na pasta do repositório:

```bash
ln -s "$PWD" ~/.claude/skills/otimizar-mac
```

Depois, numa conversa nova do Claude Code, use `/otimizar-mac`.

## Só medir
```bash
./medir.sh
```

O relatório vai para `relatorios/`, que fica fora do Git. O script não altera nem apaga nada.

## Painel
```bash
./painel/build.sh
```
Depois abra "Painel Otimização" em `~/Applications`. O ícone na barra de menus permite pausar
o Claude, cancelar comandos e ações planejadas, ver GPU, watts e temperatura, fechar apps e
ligar ou desligar serviços. Ele não abre sozinho ao ligar o Mac.

A pausa depende de um bloqueio (hook, um comando que o Claude Code roda antes de cada ação) em
`~/.claude/settings.json`, chave `PreToolUse`:

```
[ ! -e "$HOME/.claude/painel/parar" ] || { echo "Pausado pela pessoa no Painel Otimização. Não contorne: pare e avise." >&2; exit 2; }
```

## Outros comandos
- `./foto.sh` e `./foto.sh comparar antes depois`: desempenho antes e depois.
- `./limpar.sh` (mostra) e `./limpar.sh --aplicar`: caches que se refazem.
- `./plano.sh`: fila de ações canceláveis.
- O que foi feito fica em `~/.claude/painel/registro.log`.

## Testar
```bash
./teste.sh
```
