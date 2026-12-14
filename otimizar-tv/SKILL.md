---
name: otimizar-tv
description: Confere o bloqueio de anúncios da TV Samsung e guia os ajustes de privacidade e desempenho. Use quando pedirem para otimizar a TV ou tirar anúncios dela.
---

# Otimizar TV (Samsung, Tizen)

Segue o fluxo do `otimizacao-base`. `./medir.sh` antes e depois (só leitura; a TV ligada dá mais dados).

## Ordem de ganho

1. **Bloqueio na rede** (feito no modem): conferir com `medir.sh` que os anúncios são barrados e que
   `necessarios_bloqueados` está vazio.
2. **Ajustes na TV**, pela pessoa, no controle. Os nomes mudam um pouco por versão.
   - Configurações > Geral e privacidade > Termos e privacidade: desligar "Serviços de informações de
     visualização", "Anúncios baseados em interesses" e, se não usa, "Serviços de reconhecimento de voz".
   - Configurações > Geral e privacidade > opções da tela inicial: desligar "Iniciar com o Smart Hub" e
     "Executar automaticamente o último app".
   - Configurações > Suporte > Cuidados com o dispositivo: rodar, e desligar a TV da tomada por 15 segundos.
3. **Opcional, só se ela pedir:** remover apps nativos pelo modo desenvolvedor. Há um kit MIT em
   github.com/ramosand/samsung-debloat (testado em outros modelos). Exige baixar o `sdb` da Samsung e
   ligar o modo desenvolvedor na TV. Ler o script antes, rodar primeiro em simulação e perguntar.

## Nunca

Reset de fábrica, atualização forçada, bloquear `samsungcloudsolution` inteiro (a TV perde a internet).
