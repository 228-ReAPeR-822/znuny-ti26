#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p backups
TS=$(date +%F-%H%M%S)

echo "Делаем дамп базы данных..."
docker compose exec -T db sh -c \
  'exec mariadb-dump -uroot -p"$MARIADB_ROOT_PASSWORD" --single-transaction "$MARIADB_DATABASE"' \
  | gzip > "backups/znuny-db-$TS.sql.gz"

echo "Архивируем конфиг и вложения Znuny..."
cp Config.pm "backups/Config-$TS.pm"
docker compose exec -T znuny tar -czf - -C /opt/otrs/var article \
  > "backups/znuny-article-$TS.tar.gz"

echo "Готово:"
ls -lh backups/*$TS*
