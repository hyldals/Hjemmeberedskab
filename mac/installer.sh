#!/bin/bash
# Installerer automatisk offline-kopi af Hjemmeberedskab på denne Mac.
# Kør i Terminal:  bash -c "$(curl -fsSL https://hyldals.github.io/Hjemmeberedskab/mac/installer.sh)"
# Kan køres igen uden problemer: genbruger tokenen i Nøgleringen og flytter en gammel kopi fra ~/Beredskab.
set -euo pipefail
DIR="$HOME/Projects/Claude/Beredskab"
OLD="$HOME/Beredskab"
SUP="$HOME/Library/Application Support/Hjemmeberedskab"
PLIST="$HOME/Library/LaunchAgents/dk.hjemmeberedskab.offline.plist"
mkdir -p "$SUP" "$HOME/Library/LaunchAgents" "$DIR"

# 1. Stop et eventuelt kørende job, før noget flyttes (ellers opretter det den gamle mappe igen)
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true

# 2. Hent det nye opdateringsscript og tjek, at det er den nye version (GitHub Pages kan cache i op til 10 min)
curl -fsSL "https://hyldals.github.io/Hjemmeberedskab/mac/opdater-offline-kopi.sh?t=$(date +%s)" -o "$SUP/opdater-offline-kopi.sh"
if ! grep -q 'Projects/Claude/Beredskab' "$SUP/opdater-offline-kopi.sh"; then
  echo "STOP: GitHub Pages leverer stadig den gamle version af scriptet. Vent et par minutter og kør linjen igen."
  exit 1
fi
chmod +x "$SUP/opdater-offline-kopi.sh"

# 3. Flyt en gammel kopi fra ~/Beredskab
if [ -d "$OLD" ]; then
  for f in Hjemmeberedskab.html .Hjemmeberedskab-forrige.html .opdatering.log; do
    if [ -e "$OLD/$f" ] && [ ! -e "$DIR/$f" ]; then mv "$OLD/$f" "$DIR/$f"; fi
  done
  rm -f "$OLD/.DS_Store"
  if rmdir "$OLD" 2>/dev/null; then echo "Flyttet fra ~/Beredskab til ~/Projects/Claude/Beredskab."
  else echo "Bemærk: ~/Beredskab indeholder andre filer og er ikke slettet."; fi
fi

# 4. Token: genbrug den i Nøgleringen, spørg kun hvis den mangler
if security find-generic-password -s hjemmeberedskab-token -w >/dev/null 2>&1; then
  echo "Bruger den GitHub-token, der allerede ligger i Nøgleringen."
else
  echo
  echo "Indsæt GitHub-tokenen (den samme som i appen). Den gemmes i macOS' Nøglering, ikke i en fil."
  security add-generic-password -s hjemmeberedskab-token -a beredskab -w
fi

# 5. Skema: kl. 12 og ved login (og når Mac'en vågner, hvis den sov kl. 12)
cat > "$PLIST" <<PL
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
 <key>Label</key><string>dk.hjemmeberedskab.offline</string>
 <key>ProgramArguments</key><array><string>/bin/bash</string><string>$SUP/opdater-offline-kopi.sh</string></array>
 <key>StartCalendarInterval</key><dict><key>Hour</key><integer>12</integer><key>Minute</key><integer>0</integer></dict>
 <key>RunAtLoad</key><true/>
</dict></plist>
PL
launchctl bootstrap "gui/$(id -u)" "$PLIST"
sleep 8
echo
if [ -f "$DIR/.opdatering.log" ]; then echo "Seneste kørsel: $(tail -n 1 "$DIR/.opdatering.log")"; fi
if [ -f "$DIR/Hjemmeberedskab.html" ]; then
  echo "Færdig. Offline-kopien ligger i ~/Projects/Claude/Beredskab/Hjemmeberedskab.html og opdateres én gang i døgnet (kl. 12, ved login, og når Mac'en vågner, hvis den sov kl. 12)."
  open "$DIR"
else
  echo "Installeret, men første kørsel er ikke færdig endnu. Se ~/Projects/Claude/Beredskab/.opdatering.log om lidt."
fi
