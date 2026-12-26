#!/bin/bash
# Devolve a lista de uma versao anterior, se a nova deu problema. Uso: voltar-lista.sh cliente-vNN.zip   (o mesmo zip que foi publicado naquela versao)
# Quem ainda nao atualizou fica na versao antiga. Quem ja atualizou CONTINUA na nova: o launcher nunca instala versao mais velha.
# Nao mexe no minima.txt do servidor, que tem de ser baixado ANTES, senao quem esta na antiga nao entra.
set -euo pipefail
ZIP="${1:?falta o zip da versao antiga}"; D="${DESTINO:-/opt/universo/baixar/arquivos}"
N="$(mktemp -d "$D/.volta-XXXXXX")"; trap 'rm -rf "$N"' EXIT
python3 -I - "$ZIP" "$N" "$D" <<'P'
import hashlib, json, os, sys, zipfile
zip_, novo, dest = sys.argv[1:]
with zipfile.ZipFile(zip_) as z:
    for n in ('manifesto.json', 'versao.json'): z.extract(n, novo)
m = json.load(open(f'{novo}/manifesto.json')); v = json.load(open(f'{novo}/versao.json'))
if (v['versao'], v['minima']) != (m['versao'], m['minima']): sys.exit('manifesto.json e versao.json nao combinam. Nada mudou.')
for p in list(m['pacotes'].values()) + ([m['launcher']] if m.get('launcher') else []):
    f = f"{dest}/{p['url']}"
    if not os.path.exists(f) or hashlib.sha256(open(f, 'rb').read()).hexdigest() != p['sha256']: sys.exit(f"Falta ou esta com defeito: {p['url']}. Nada mudou.")
print('Lista de volta: versao', m['versao'], 'minima', m['minima'])
P
chmod 644 "$N"/*
# versao.json primeiro: e ele que obriga a atualizar.
mv -f "$N/versao.json" "$D/"; mv -f "$N/manifesto.json" "$D/"
echo LISTA-VOLTOU
