#!/usr/bin/env python3
# Copyright (C) 2026 Gianmarco Florio
# SPDX-License-Identifier: GPL-3.0-or-later
#
# This file is part of Katáloga.
#
# Katáloga is free software: you can redistribute it and/or modify it under
# the terms of the GNU General Public License as published by the Free Software
# Foundation, either version 3 of the License, or (at your option) any later
# version.
#
# Katáloga is distributed in the hope that it will be useful, but WITHOUT ANY
# WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR
# A PARTICULAR PURPOSE. See the GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License along with
# Katáloga. If not, see <https://www.gnu.org/licenses/>.

"""Mette nel sito i caratteri di riserva, perché il browser non li chieda a Google.

Quando il sito deve mostrare un carattere che i font di Katáloga non hanno
(un'emoji, un titolo in cinese, in arabo...), il motore di Flutter scarica un
font Noto che lo contiene. Di suo li scarica da fonts.gstatic.com, cioè da
Google, che vede così l'indirizzo IP di chi usa il sito. web/flutter_bootstrap.js
gli dice invece di prenderli da fonts/ sul sito stesso: questo programma, dopo
`flutter build web`, li scarica una volta sola (durante la costruzione del
sito, non da chi lo usa) e li mette lì, con gli stessi nomi.

Uso:
  python3 tools/web-fonts/fetch_fallback_fonts.py build/web          # scarica
  python3 tools/web-fonts/fetch_fallback_fonts.py build/web --check  # controlla soltanto

Si ferma con un errore se un font non arriva o se l'elenco non si trova: meglio
un sito non aggiornato che un sito che torna a chiedere i font a Google.
"""

import argparse
import concurrent.futures
import pathlib
import re
import sys
import time
import urllib.request

GOOGLE_FONTS = 'https://fonts.gstatic.com/s/'
# I percorsi dei font nell'elenco di Flutter: "notosanssc/v36/<nome>.<n>.woff2".
FONT_PATH = re.compile(r'"([a-z0-9]+/v[0-9]+/[A-Za-z0-9_.-]+\.(?:woff2|woff|ttf|otf))"')
# Sotto questo numero l'elenco è cambiato e il programma va rivisto.
MIN_FONTS = 100
LOCAL_DIR = 'fonts'
CONFIG = re.compile(r"fontFallbackBaseUrl\s*:")


def font_paths(build: pathlib.Path) -> list[str]:
    js = (build / 'main.dart.js').read_text(encoding='utf-8')
    if GOOGLE_FONTS not in js:
        sys.exit(f'In main.dart.js non trovo {GOOGLE_FONTS}: il motore di Flutter è cambiato, rivedi questo programma.')
    paths = sorted(set(FONT_PATH.findall(js)))
    if len(paths) < MIN_FONTS:
        sys.exit(f'Trovati solo {len(paths)} font di riserva in main.dart.js (ne aspettavo almeno {MIN_FONTS}).')
    return paths


def check_config(build: pathlib.Path) -> None:
    bootstrap = (build / 'flutter_bootstrap.js').read_text(encoding='utf-8')
    if not CONFIG.search(bootstrap):
        sys.exit('flutter_bootstrap.js non imposta fontFallbackBaseUrl: il sito chiederebbe i font a Google.')


def download(path: str, target: pathlib.Path) -> int:
    url = GOOGLE_FONTS + path
    for attempt in range(4):
        try:
            request = urllib.request.Request(url, headers={'User-Agent': 'Kataloga-build'})
            with urllib.request.urlopen(request, timeout=60) as response:
                data = response.read()
            if not data:
                raise OSError('file vuoto')
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
            return len(data)
        except OSError as e:
            if attempt == 3:
                raise OSError(f'{url}: {e}') from e
            time.sleep(2 ** attempt)
    raise AssertionError


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument('build', type=pathlib.Path, help='la cartella del sito costruito (build/web)')
    parser.add_argument('--check', action='store_true', help='controlla soltanto, senza scaricare')
    args = parser.parse_args()

    check_config(args.build)
    paths = font_paths(args.build)
    if args.check:
        print(f'{len(paths)} font di riserva da mettere nel sito; flutter_bootstrap.js è a posto.')
        return

    out = args.build / LOCAL_DIR
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as pool:
        sizes = list(pool.map(lambda p: download(p, out / p), paths))
    notice = pathlib.Path(__file__).with_name('NOTICE.txt')
    (out / 'NOTICE.txt').write_text(notice.read_text(encoding='utf-8'), encoding='utf-8')
    print(f'{len(paths)} font di riserva in {out} ({sum(sizes) / 1e6:.1f} MB).')


if __name__ == '__main__':
    main()
