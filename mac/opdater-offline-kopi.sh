#!/bin/bash
# Hjemmeberedskab: bygger en frisk offline-kopi (app + nyeste data) i ~/Projects/Claude/Beredskab.
# Køres én gang i døgnet af launchd (kl. 12 og ved login). Fejler noget (fx intet net), røres den eksisterende kopi ikke.
set -euo pipefail
DIR="$HOME/Projects/Claude/Beredskab"
APP_URL="https://hyldals.github.io/Hjemmeberedskab/index.html"
DATA_API="https://api.github.com/repos/hyldals/hjemmeberedskab-data/contents/data.json"
LOG="$DIR/.opdatering.log"
mkdir -p "$DIR"
TOKEN="$(security find-generic-password -s hjemmeberedskab-token -w 2>/dev/null)" || { echo "$(date '+%F %T') Ingen token i Nøgleringen" >> "$LOG"; exit 1; }
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
curl -fsS --max-time 30 "$APP_URL" -o "$TMP/app.html"
curl -fsS --max-time 30 -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github.raw+json" -H "X-GitHub-Api-Version: 2022-11-28" "$DATA_API" -o "$TMP/data.json"
grep -q 'id="embedded-state"' "$TMP/app.html"
grep -q '"settings"' "$TMP/data.json"
perl -e 'local $/; open A,"<",$ARGV[0] or die; my $a=<A>; open D,"<",$ARGV[1] or die; my $d=<D>; $d=~s/</\\u003c/g; $a=~s{(<script type="application/json" id="embedded-state">).*?(</script>)}{$1$d$2}s or die "markør ikke fundet"; print $a' "$TMP/app.html" "$TMP/data.json" > "$TMP/ny.html"
[ -f "$DIR/Hjemmeberedskab.html" ] && cp "$DIR/Hjemmeberedskab.html" "$DIR/.Hjemmeberedskab-forrige.html"
mv "$TMP/ny.html" "$DIR/Hjemmeberedskab.html"
echo "$(date '+%F %T') OK" >> "$LOG"
tail -n 200 "$LOG" > "$LOG.tmp" && mv "$LOG.tmp" "$LOG"
