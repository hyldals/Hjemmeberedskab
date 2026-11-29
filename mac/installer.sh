#!/bin/bash
# Installerer automatisk offline-kopi af Hjemmeberedskab på denne Mac.
# Kør i Terminal:  bash -c "$(curl -fsSL https://hyldals.github.io/Hjemmeberedskab/mac/installer.sh)"
set -euo pipefail
SUP="$HOME/Library/Application Support/Hjemmeberedskab"
PLIST="$HOME/Library/LaunchAgents/dk.hjemmeberedskab.offline.plist"
mkdir -p "$SUP" "$HOME/Library/LaunchAgents" "$HOME/Beredskab"
curl -fsSL https://hyldals.github.io/Hjemmeberedskab/mac/opdater-offline-kopi.sh -o "$SUP/opdater-offline-kopi.sh"
chmod +x "$SUP/opdater-offline-kopi.sh"
echo
echo "Indsæt GitHub-tokenen (den samme som i appen). Den gemmes i macOS' Nøglering, ikke i en fil."
security delete-generic-password -s hjemmeberedskab-token >/dev/null 2>&1 || true
security add-generic-password -s hjemmeberedskab-token -a beredskab -w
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
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
sleep 5
if [ -f "$HOME/Beredskab/Hjemmeberedskab.html" ]; then
  echo "Færdig. Offline-kopien ligger i ~/Beredskab/Hjemmeberedskab.html og opdateres én gang i døgnet (kl. 12, ved login, og når Mac'en vågner, hvis den sov kl. 12)."
  open "$HOME/Beredskab"
else
  echo "Installeret, men første kørsel er ikke færdig endnu. Se ~/Beredskab/.opdatering.log om lidt."
fi
