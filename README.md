# LibreOffice Writer for the browser: build recipe

Builds LibreOffice Writer as WebAssembly with a screen (Qt 5) and threads, from the official signed LibreOffice source, on GitHub's own machines. Unofficial: not made or endorsed by The Document Foundation.

Start it from **Actions > Build > Run workflow**. A build that runs past GitHub's six-hour limit carries on in a second job. The result is the `engine` artifact: `soffice.js`, `soffice.wasm` and `soffice.data` (Brotli-compressed), `soffice.data.js.metadata`, licenses and checksums. Pages that use it must send `Cross-Origin-Opener-Policy: same-origin` and `Cross-Origin-Embedder-Policy: require-corp`.

| File | What it does |
|---|---|
| `versions.env` | Every version and commit used |
| `tools.sh` | Prepares the machine |
| `qt.sh` | Emscripten and Qt |
| `libreoffice.sh` | Checks the source signatures, builds, packs |
| `patches/` | Our changes to LibreOffice |
| `extras.sh`, `extras.py` | Adds US English spelling and stand-ins for Georgia and Aptos, and drops fonts for some scripts (Arabic, Lao, Georgian and others). Needs no compiling: it repacks `soffice.data` |
| `fonts.env`, `fonts.sha256` | Which font files, from [google/fonts](https://github.com/google/fonts) |

## Source and licenses

The source is LibreOffice's own (address in `versions.env`), Qt from [allotropia/qt5](https://github.com/allotropia/qt5) and [allotropia/qtbase](https://github.com/allotropia/qtbase), plus `patches/`. The dictionary is LibreOffice's own. The two added fonts are Gelasio and Hanken Grotesk, resized and renamed, under the SIL Open Font License. LibreOffice is under MPL 2.0. Qt's browser plugin is under GPLv3 and is built in, so the finished engine as a whole is under GPLv3. The scripts here are under the MIT license.
