#!/bin/bash
PLIST="$HOME/Library/LaunchAgents/dk.hjemmeberedskab.offline.plist"
launchctl bootout "gui/$(id -u)" "$PLIST" 2>/dev/null || true
rm -f "$PLIST"; rm -rf "$HOME/Library/Application Support/Hjemmeberedskab"
security delete-generic-password -s hjemmeberedskab-token >/dev/null 2>&1 || true
echo "Automatisk offline-kopi er slået fra. Filerne i ~/Projects/Claude/Beredskab er ikke slettet."
