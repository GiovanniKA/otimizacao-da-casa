# Pesquisa para os próximos temas (13/12/2026)

Vimos resumos e trechos; nada foi instalado. Escrevemos o nosso, sem copiar código.

| Projeto | Licença | Ideia | Usada em |
|---|---|---|---|
| tw93/Mole | GPL-3.0 (copiar código obrigaria a abrir o nosso) | simular antes de agir | Mac |
| davila7/claude-code-templates, mac-storage-cleaner | MIT | níveis seguro/perguntar/nunca; registro de ações | Mac |
| thequert/cc-reaper | Apache-2.0 | achar processos que o Claude deixa para trás | painel |
| m1ckc3s/claude-status-bar | MIT | ícone na barra de menus | painel |
| Gathin23/cleanyourtv | licença própria, não copiar | desativar em vez de desinstalar, via ADB (controle do Android pela rede) | TV |
| affaan-m/everything-claude-code, homelab-network-readiness | não conferida | inventário e plano de volta antes de mexer na rede | internet, anúncios |

## TV
Falta saber marca e modelo. Ferramentas via ADB servem para Android/Google TV; em Samsung e
LG o caminho tende a ser bloqueio por DNS.

## Internet e anúncios
Antes de mudar: anotar modem, roteador, quem distribui endereços e DNS, e como voltar atrás.
Manter um caminho funcionando até a internet. Pi-hole ou AdGuard Home pedem um aparelho
sempre ligado; conferir o que o modem faz sozinho.

## Para depois: Raycast
Pedido em 13/12/2026: estudar o Raycast para manter só o que se usa (hoje, a busca em
Control+Espaço). É um app fechado: os termos provavelmente proíbem engenharia reversa, e
alterar o app quebra a assinatura dele. Caminhos: (1) ver de fora o que ele faz e gasta e
desligar o que sobra nos ajustes dele; (2) escrever a nossa busca, só com o que se usa;
(3) usar o Spotlight.

## Anúncios e rede de casa (2026-12-14)

Testado sem mudar nada:
- O modem (ZTE F6600P) deixa trocar o DNS entregue à casa: Network > DNS. Valor atual: tudo zero (automático).
- Control D grátis (76.76.2.2 e 76.76.10.2): 8 ms, 30 de 30 respostas, bloqueia os endereços de anúncio e
  rastreio da Samsung testados (samsungads, samsungtvads, samsungacr, samsungadhub, acr-us-prd).
- AdGuard público: bloqueia, mas cerca de 120 ms daqui. NextDNS: rápido (6 ms), mas pede conta e tem
  limite de 300 mil consultas por mês no plano grátis.
- A casa não recebe IPv6 (o Mac só tem endereço local), então o bloqueio por DNS não é contornado por ali.
- Safari já tem o AdGuard; o Chrome não tem bloqueador.

Por ordem de ganho: DNS no modem; desligar na TV "informações de visualização" e "anúncios por interesse";
uBlock Origin Lite no Chrome; perguntar à operadora sobre um ponto Wi-Fi extra (não confirmado no plano);
conferir WPS no modem.

Não vale: Pi-hole (pede um aparelho sempre ligado); liberar Telnet ou usar falhas no modem.

Para o tema TV (ler o código antes): [samsung-debloat](https://github.com/ramosand/samsung-debloat) e
[tv-dns-blocklist](https://github.com/Okazakee/tv-dns-blocklist).

**Aplicado em 2026-12-14:** DNS do modem (Network > DNS) de 0.0.0.0 para 76.76.2.2 e 76.76.10.2.
Para desfazer: zerar os oito campos e Apply. Conferido do Mac: bloqueia doubleclick e samsungads, e
Google, Globo, Netflix, YouTube e GitHub abrem. Wi-Fi em WPA2-AES; não há opção de WPS nas telas vistas.
