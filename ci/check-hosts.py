"""Reject missing or cross-host native assets before packaging."""
import json
from pathlib import Path

names = [p['repo'] for p in json.loads(Path('plugins.json').read_text(encoding='utf8'))['plugins']]
required = {name + ext for name in names for ext in ('.dlx', '.dll')}
required.update(['ikun_updater.dll', 'slfont.dat', 'dxfdwg_export.def',
                 'type_layout_dxfdwg_export.def', 'type_layout_guide.bmp'])
for host in ('1847', '2612'):
    root = Path('out/payload') / host
    actual = {p.name for p in root.iterdir() if p.is_file()}
    if actual != required:
        raise SystemExit(f'{host}: unexpected or missing assets {required ^ actual}')
    for file in root.glob('*.dll'):
        data = file.read_bytes()
        flag = ('--host ' + host).encode('ascii' if file.stem == 'ikun_updater' else 'utf-16le')
        if flag not in data or b'ufusr\0' not in data or b'ufusr_ask_unload\0' not in data:
            raise SystemExit(f'{file}: wrong host or missing exports')
    print(host, len(actual), 'assets checked')
