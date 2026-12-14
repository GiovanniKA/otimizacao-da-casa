#!/usr/bin/env python3
"""Acha arquivos repetidos, parados há muito tempo e candidatos a lixo. Só lê.

Uso: analisar.py [pasta]   (padrão: a sua conta)
Grava um relatório em relatorios/ e imprime o caminho.
"""
import hashlib
import os
import stat
import sys
import time
from collections import defaultdict

MB, GB, DIA = 1024 ** 2, 1024 ** 3, 86400
SEM_ARQUIVO_LOCAL = 0x40000000  # só na nuvem: ler faria o iCloud baixar
# Onde repetido é normal ou mexer quebra algo.
PULAR = {"Library", ".Trash", "node_modules", ".git", ".venv", "venv", "miniconda3", "Applications"}
PACOTES = (".app", ".photoslibrary")
TIPOS = {
    "instaladores": (".dmg", ".pkg", ".iso", ".exe", ".msi"),
    "compactados": (".zip", ".rar", ".7z", ".tar", ".gz"),
    "vídeos": (".mp4", ".mov", ".mkv", ".avi", ".m4v"),
}


def arquivos(raiz):
    for pasta, subs, nomes in os.walk(raiz):
        subs[:] = [s for s in subs if s not in PULAR and not s.endswith(PACOTES)]
        for nome in nomes:
            caminho = os.path.join(pasta, nome)
            try:
                s = os.lstat(caminho)
            except OSError:
                continue
            if stat.S_ISREG(s.st_mode) and not getattr(s, "st_flags", 0) & SEM_ARQUIVO_LOCAL:
                yield caminho, s


def resumo(caminho, limite=None):
    h = hashlib.sha256()
    try:
        with open(caminho, "rb") as f:
            if limite:
                h.update(f.read(limite))
            else:
                for bloco in iter(lambda: f.read(4 * MB), b""):
                    h.update(bloco)
    except OSError:
        return None
    return h.hexdigest()


def repetidos(lista, minimo=MB):
    """Grupos de arquivos com o mesmo conteúdo: tamanho, depois começo, depois inteiro."""
    grupos = defaultdict(list)
    vistos = set()
    for caminho, s in lista:
        if s.st_size >= minimo and (s.st_dev, s.st_ino) not in vistos:
            vistos.add((s.st_dev, s.st_ino))
            grupos[s.st_size].append(caminho)
    for limite in (64 * 1024, None):
        novos = defaultdict(list)
        for chave, caminhos in grupos.items():
            if len(caminhos) < 2:
                continue
            for c in caminhos:
                r = resumo(c, limite)
                if r:
                    novos[(chave[0] if isinstance(chave, tuple) else chave, r)].append(c)
        grupos = novos
    return sorted(((k[0], v) for k, v in grupos.items() if len(v) > 1),
                  key=lambda g: -g[0] * (len(g[1]) - 1))


def tam(n):
    return f"{n / GB:.1f} GB" if n >= GB else f"{n / MB:.0f} MB"


def data(t):
    return time.strftime("%d/%m/%Y", time.localtime(t))


def main():
    casa = os.path.expanduser("~")
    raiz = sys.argv[1] if len(sys.argv) > 1 else casa
    agora = time.time()
    lista = list(arquivos(raiz))
    curto = lambda c: c.replace(casa, "~", 1)
    saida = [f"# Análise de espaço, {data(agora)}", f"{len(lista)} arquivos, {tam(sum(s.st_size for _, s in lista))}.",
             "Fora da busca: Library, ambientes de código, apps, biblioteca de Fotos e Lixeira."]

    grupos = repetidos(lista)
    sobra = sum(t * (len(v) - 1) for t, v in grupos)
    saida += ["", f"## Repetidos: {len(grupos)} grupos, até {tam(sobra)} a mais",
              "Cópias feitas pelo Finder podem dividir o mesmo espaço; nesse caso o ganho é menor."]
    for t, caminhos in grupos[:60]:
        saida.append(f"- {len(caminhos)} x {tam(t)}")
        saida += [f"    - {curto(c)}" for c in sorted(caminhos)]

    # "Parado": nem alterado nem aberto há um ano (a data de abertura do macOS é aproximada).
    parados = sorted(((s.st_size, c, max(s.st_mtime, s.st_atime)) for c, s in lista
                      if s.st_size >= 100 * MB and agora - max(s.st_mtime, s.st_atime) > 365 * DIA), reverse=True)
    saida += ["", f"## Grandes e parados há mais de um ano: {len(parados)}, {tam(sum(p[0] for p in parados))}"]
    saida += [f"- {tam(t)}  {data(u)}  {curto(c)}" for t, c, u in parados[:40]]

    for tipo, finais in TIPOS.items():
        itens = sorted(((s.st_size, c, s.st_mtime) for c, s in lista if c.lower().endswith(finais)), reverse=True)
        saida += ["", f"## {tipo.capitalize()}: {len(itens)}, {tam(sum(i[0] for i in itens))}"]
        saida += [f"- {tam(t)}  {data(m)}  {curto(c)}" for t, c, m in itens[:20]]

    pastas = defaultdict(lambda: [0, 0.0, 0])
    downloads = os.path.join(casa, "Downloads") + os.sep
    for c, s in lista:
        if c.startswith(downloads):
            p = pastas[c[len(downloads):].split(os.sep)[0]]
            p[0] += s.st_size
            p[1] = max(p[1], s.st_mtime)
            p[2] += 1
    saida += ["", "## Downloads por item"]
    saida += [f"- {tam(t)}  última mudança {data(m)}  {n} arq.  {nome}"
              for nome, (t, m, n) in sorted(pastas.items(), key=lambda i: -i[1][0])[:30]]

    destino = os.environ.get("RELATORIOS") or os.path.join(os.path.dirname(os.path.realpath(__file__)), "relatorios")
    os.makedirs(destino, exist_ok=True)
    arquivo = os.path.join(destino, time.strftime("espaco-%Y-%m-%d_%H%M%S.md"))
    with open(arquivo, "w") as f:
        f.write("\n".join(saida) + "\n")
    print(arquivo)


if __name__ == "__main__":
    main()
