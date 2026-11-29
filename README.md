# Hjemmeberedskab

Offline-app til familiens hjemmeberedskab efter myndighedernes anbefalinger ("Forberedt på kriser").

- **Online:** https://hyldals.github.io/hjemmeberedskab/ (GitHub Pages). Data synkroniseres til det private repo `hyldals/hjemmeberedskab-data` med en fine-grained token, som kun gemmes i hver enheds browser.
- **Offline:** Appen er én selvstændig HTML-fil. Under *Data → Gem app med data* downloades en kopi med alle data indbygget. Den virker uden internet og er den primære krisekopi på Mac'en.
- **Ingen personlige data i dette repo.** Det er offentligt og indeholder kun app-koden.

Filer: `index.html` (hele appen), `sw.js` (offline-cache), `manifest.webmanifest` og ikoner (installation i Dock og på hjemmeskærm).
