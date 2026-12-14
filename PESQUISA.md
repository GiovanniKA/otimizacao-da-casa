# Pesquisa e resultados (2026-12-13)

## O que funcionou aqui
Modem de operadora ZTE F6600P, Mac a um cômodo e um corredor de distância.
Único ajuste: canal do 5 GHz de Auto (estava no 116) para 149. Largura, modo e potência sem mudança.

| | Antes | 149, medida 1 | 149, medida 2 |
|---|---|---|---|
| Baixar (Mbps) | 144 | 207 | 236 |
| Enviar (Mbps) | 97 | 86 | 97 |
| Sinal (dBm) | -74 | -74 | -70 |
| Ping até a internet, médio / pior (ms) | 16 / 112 | 8 / 38 | 7 / 32 |

Ressalva: o "antes" é uma única medida e todas são do mesmo dia. Vale repetir em outro horário.
Plano contratado: 750 Mbps. A distância continua sendo o limite principal.

### Largura e canal (mesmo dia)
| 5 GHz | Baixar (Mbps) | Ping internet médio / pior (ms) |
|---|---|---|
| 149, largura Auto | 207 e 236 | 8 / 38 e 7 / 32 |
| 149, 80 MHz | 201 e 222 | 8 / 26 e 11 / 34 |
| 36, 80 MHz | 184 | 18 / 125 |

Ficar no 149; 80 MHz ou Auto empatam. O 36 foi pior. Na rede de 2,4 GHz, do mesmo lugar: 27 Mbps.

**Estado final: canal 149, largura Auto.** Medida final: 216 para baixar, 95 para enviar, ping 7 / 35 ms.

## Testado e sem problema
- DNS: o do modem responde em 7 ms (mediana), igual aos públicos (6 a 9 ms). Não vale trocar por velocidade.
- MTU 1500, sem VPN.

## Observado, sem ajuste feito
- Com download e upload ao mesmo tempo, a resposta sobe para uns 420 ms (o macOS classifica como "Low").
  Só se resolve com controle de fila no roteador; não vi essa opção nas telas do modem que abri.
- O Mac não tinha endereço IPv6 global.
- Depois do Apply, o Mac reconectou primeiro na rede de 2,4 GHz e só depois voltou à de 5 GHz. Conferir antes de medir.

## Projetos parecidos (só lidos, nada instalado)
- [zemul/wifi-optimizer](https://github.com/zemul/wifi-optimizer) (MIT): foco no pior ping e nos picos, não só na média;
  cita AirDrop/AWDL, vizinho em 160 MHz e canal DFS como causas; relata ganho fixando o 149 em 80 MHz.
- [iAmCorey/wifi-optimizer](https://github.com/iAmCorey/wifi-optimizer) (MIT): separa diagnóstico de ajuste e exige
  valor de volta antes de mudar; avisa que o 149 não é regra universal.
- [gist wifi-audit](https://gist.github.com/claytoncollie/6fa5db2ad2dbec6f778f69a765b53b6e): faixas de referência de sinal e ping.

Ideias para aproveitar: repetir a medida em horários diferentes; se os picos voltarem, testar com o AirDrop desligado.

## Ferramentas para o modem (não usar)
Existem scripts que ligam Telnet e extraem a configuração do F6600P, como
[zte-f6600p-exporter](https://github.com/vevsvevs/zte-f6600p-exporter) (AGPL). Mexem em áreas privilegiadas
de um aparelho da operadora e não são necessários: a tela normal já tem canal, largura e potência.

## Próximos testes, um de cada vez
1. Modem mais alto e em lugar aberto (sem custo).
2. Repetir a medida do 149 em outro horário (já agendado).
3. Só se ainda faltar: cabo, ou um segundo ponto de Wi-Fi. O aparelho é anunciado com EasyMesh, mas não
   achei confirmação de que a operadora libera. Perguntar antes de comprar.

Não confirmei o limite de potência da Anatel para o canal 149.
