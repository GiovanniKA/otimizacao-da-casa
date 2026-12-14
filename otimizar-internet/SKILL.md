---
name: otimizar-internet
description: Mede o Wi-Fi e a internet de casa, mostra o que dá para melhorar e compara antes e depois. Use quando pedirem para otimizar a internet, o Wi-Fi ou o modem.
---

# Otimizar internet

Segue o fluxo do `otimizacao-base`: antes, propor, a pessoa escolhe, um ajuste por vez, medir.

1. Pergunte onde o computador é usado, a velocidade contratada e o que incomoda.
2. `./medir.sh` (uns 3 minutos, só leitura) no lugar onde a pessoa usa. Esse é o "antes".
3. Proponha na ordem, do sem custo para o com custo:
   - posição do modem (alto, aberto, longe de metal, parede grossa e eletrônicos);
   - 5 GHz: canal e largura (compare com as redes vizinhas);
   - 2,4 x 5 GHz com nomes separados, para saber em qual o aparelho está;
   - só se nada bastar: cabo, ou um segundo ponto de Wi-Fi (perguntar antes de comprar).
4. Um ajuste de cada vez, e `./medir.sh` de novo; `./medir.sh comparar antes depois`.

Referência de sinal (dBm): acima de -60 bom; de -60 a -70 razoável; abaixo de -70 fraco.

## Modem

- A sessão pode cair durante uma medição de 3 minutos: não deixe o modem num teste pior enquanto mede sem ter como voltar; avise a pessoa de que talvez precise entrar de novo.

- Primeiro teste barato: se o 5 GHz está em Auto num canal de 100 a 128, experimente o 149 (ver PESQUISA.md).
- Depois do Apply o computador pode voltar na rede de 2,4 GHz: confira `banda_ghz` antes de comparar.
- A sessão do modem expira rápido; peça para a pessoa entrar só na hora de mexer.
- Para clicar no modem é preciso o Chrome com a extensão do Claude: o navegador do app recusa o certificado.

- Quem entra na tela do modem é a pessoa, no navegador dela. Nunca digite a senha nem a grave.
- Anote o valor anterior de tudo o que for mudado, em `relatorios/`, para poder desfazer.
- Avise antes: mudar o Wi-Fi derruba a conexão por alguns segundos, para a casa toda.
- Nunca: reset de fábrica, atualização de firmware, dados de conexão do provedor (PPPoE).
- `entrar.command`: a pessoa roda (duplo clique) para digitar a senha no modem. O Claude nunca roda nem lê `~/.modem-senha`.
