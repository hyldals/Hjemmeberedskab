# Hjemmeberedskab

Offline-app til familiens hjemmeberedskab efter myndighedernes anbefalinger ("Forberedt på kriser").

- **Online:** https://hyldals.github.io/Hjemmeberedskab/ (GitHub Pages). Data synkroniseres til det private repo `hyldals/hjemmeberedskab-data` med en fine-grained token, som kun gemmes i hver enheds browser.
- **Offline:** Appen er én selvstændig HTML-fil. Under *Data → Gem app med data* downloades en kopi med alle data indbygget. Den virker uden internet og er den primære krisekopi på Mac'en.
- **Ingen personlige data i dette repo.** Det er offentligt og indeholder kun app-koden.

Filer: `index.html` (hele appen), `sw.js` (offline-cache), `manifest.webmanifest` og ikoner (installation i Dock og på hjemmeskærm).

## Automatisk offline-kopi på Mac'en
Kør i Terminal: `bash -c "$(curl -fsSL https://hyldals.github.io/Hjemmeberedskab/mac/installer.sh)"`

Scriptet gemmer tokenen i macOS' Nøglering og bygger én gang i døgnet (kl. 12 og ved login) `~/Projects/Claude/Beredskab/Hjemmeberedskab.html` (app + nyeste data fra det private repo). Er nettet nede, røres den eksisterende kopi ikke. Fjern igen med `mac/afinstaller.sh`.
