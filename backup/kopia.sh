#!/bin/bash
# Codzienna kopia danych Demo Fit + Demo Gym (cron: /etc/cron.d/demo-kopia, 03:30).
#   bash kopia.sh            → $CEL/demo-RRRR-MM-DD_GGMM.tar.gz, starsze niż $DNI dni są usuwane
# Bazy SQLite kopiowane są API backupu SQLite (spójnie, także w trakcie zapisu), reszta plików wprost.
# Kopie zawierają dane osobowe i pliki .env (sekrety) – katalog tylko dla roota.
set -euo pipefail
FIT_DANE="${FIT_DANE:-/var/lib/openfit/dane}"
GYM_DIR="${GYM_DIR:-/root/demo/demo-gym}"
FIT_DIR="${FIT_DIR:-/root/demo/demo-fit}"
CEL="${CEL:-/var/backups/demo}"
DNI="${DNI:-14}"

umask 077
mkdir -p "$CEL"
TMP=$(mktemp -d "$CEL/.tmp.XXXXXX")
trap 'rm -rf -- "$TMP"' EXIT

# Demo Fit: spójna kopia każdej bazy SQLite
mkdir -p "$TMP/fit"
for db in "$FIT_DANE"/*.sqlite; do
  [ -e "$db" ] || continue
  case "$(basename "$db")" in off-cache.sqlite) continue ;; esac   # pamięć podręczna, odtwarza się sama
  python3 -c 'import sqlite3,sys; s=sqlite3.connect(f"file:{sys.argv[1]}?mode=ro", uri=True); d=sqlite3.connect(sys.argv[2]); s.backup(d); d.close(); s.close()' "$db" "$TMP/fit/$(basename "$db")"
done
cp -p "$FIT_DIR/.env" "$TMP/fit/env" 2>/dev/null || true

# Demo Gym: pliki JSON zapisywane atomowo (zapis do pliku tymczasowego i zmiana nazwy), więc kopia plików jest spójna
mkdir -p "$TMP/gym"
cp -a "$GYM_DIR/data" "$TMP/gym/data"
cp -p "$GYM_DIR/.env" "$TMP/gym/env" 2>/dev/null || true

PLIK="$CEL/demo-$(date +%F_%H%M).tar.gz"
tar -C "$TMP" -czf "$PLIK.part" fit gym
mv "$PLIK.part" "$PLIK"
find "$CEL" -maxdepth 1 -name 'demo-*.tar.gz' -mtime +"$DNI" -delete
echo "kopia: $PLIK ($(du -h "$PLIK" | cut -f1))"
