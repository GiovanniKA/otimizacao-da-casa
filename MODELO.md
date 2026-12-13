# Modelo de skill de otimização

## O que cada repositório tem
- `SKILL.md`: o comando, com nome `otimizar-<tema>`.
- Um script de medição que só lê, quando der para medir por script.
- Um teste pequeno do script.
- `.gitignore` com `relatorios/`.
- Atalho em `~/.claude/skills/otimizar-<tema>` apontando para a pasta do repositório.

## Fluxo
0. Foto de antes (os números que o tema pode melhorar).
1. Medir.
2. Mostrar os problemas, do maior ganho para o menor.
3. A pessoa escolhe o que fazer.
4. Aplicar só o que foi escolhido.
5. Medir de novo.
6. Foto de depois e comparação, em `relatorios/`. Só essas duas fotos; nada medindo no fundo.

Exemplos do que fotografar: internet (velocidade, latência), anúncios (percentual bloqueado),
TV (tempo para abrir apps, espaço livre). Ações passam pela fila do painel (`plano.sh` do
`otimizar-mac`), para poderem ser canceladas.

## Regras
- Nada muda sem ok.
- Apagar vai para a Lixeira. O que não tiver volta é avisado antes.
- Nenhuma senha, IP, nome de rede ou relatório no Git.
- Nada é baixado ou instalado sem perguntar.
- Código compartilhado só se dois temas realmente precisarem.
