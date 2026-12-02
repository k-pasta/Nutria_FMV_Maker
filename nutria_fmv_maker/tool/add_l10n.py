"""Adds strings to the three ARB files, after an anchor key.

usage (from nutria_fmv_maker/): python tool/add_l10n.py <strings.json>
strings.json: {"after": "<anchor key>", "strings": {"key": {"en": .., "el": .., "fr": ..}}}
Keys that already exist are replaced in place. "@key" entries (placeholders)
are given per language too; usually only "en".
"""
import json
import pathlib
import sys

root = str(pathlib.Path(__file__).resolve().parent.parent / 'lib' / 'l10n')
spec = json.load(open(sys.argv[1], encoding='utf-8'))
anchor = spec['after']
for lang in ('en', 'el', 'fr'):
    path = f'{root}/app_{lang}.arb'
    data = json.load(open(path, encoding='utf-8'))
    out = {}
    pending = {k: v[lang] for k, v in spec['strings'].items() if k not in data and lang in v}
    for k, v in data.items():
        out[k] = spec['strings'][k].get(lang, v) if k in spec['strings'] else v
        if k == anchor:
            out.update(pending)
            pending = {}
    assert not pending, f'anchor {anchor} not found in {lang}'
    with open(path, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(out, f, ensure_ascii=False, indent=2)
        f.write('\n')
print('ok')
