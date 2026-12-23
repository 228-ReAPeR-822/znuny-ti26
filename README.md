# Znuny Helpdesk (Docker)

Автор: Лялькин Геннадий

Self-hosted helpdesk для интернет-провайдера: Znuny 6.5.25 + MariaDB 11.4 + Nginx (TLS) + Mailpit.

## Состав стека

- `cygnusnetworks/znuny:6.5.25` — веб-приложение Znuny
- `mariadb:11.4` — база данных
- `nginxinc/nginx-unprivileged:1.27-alpine` — reverse proxy, TLS, заголовки безопасности, rate limiting
- `alpine:3.20` — генерация самоподписанного сертификата (`certgen`)
- `axllent/mailpit:v1.35.1` — локальный SMTP-перехватчик писем

## Установка

1. Подготовить окружение и конфиг:
```bash
cp .env.example .env
cp Config.pm.example Config.pm
chmod 600 .env
# отредактировать пароли в .env и Config.pm
```

2. Добавить домен в `/etc/hosts`:
```bash
echo "127.0.0.1 znuny.helpdesk.local" | sudo tee -a /etc/hosts
```

3. Запустить стек:
```bash
docker compose up -d
docker compose logs -f znuny
```

При первом запуске контейнер `znuny-init` автоматически развернёт схему БД и задаст пароль администратора из `.env`.

## Доступ

- Панель агента: `https://znuny.helpdesk.local/` (редирект на `/otrs/index.pl`)
- Портал клиента: `https://znuny.helpdesk.local/otrs/customer.pl`
- Первый вход: `root@localhost` / пароль `ZNUNY_ADMIN_PASSWORD` из `.env`
- Почта (Mailpit): `http://127.0.0.1:8025/`

## Бэкап и восстановление

```bash
./scripts/backup.sh
./scripts/restore.sh
```

Дампы БД, копия `Config.pm` и архивы вложений сохраняются в `backups/` (исключён из Git).

## Безопасность

- Наружу открыты только 80/443 (Nginx); БД и приложение доступны только во внутренней сети `znuny_net`, Mailpit привязан к `127.0.0.1`.
- TLS 1.2/1.3, HTTP→HTTPS, HSTS, CSP, `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Permissions-Policy`.
- Rate limiting в Nginx на точки входа и общий трафик.
- Закрытая саморегистрация клиентов, разграничение прав по группам и очередям, ограничение таймаута сессии (1800 с).
- Секреты хранятся в `.env` и `Config.pm` (в Git не коммитятся).

