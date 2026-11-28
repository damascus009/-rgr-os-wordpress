# WordPress у Docker Compose — РГР з операційних систем

Автор: Сергій Юрійович Горобець, ПП-24-1.

## Архітектура

Nginx (HTTPS :443) → WordPress (PHP-FPM :9000) → MySQL (:3306).
Порт :80 перенаправляє на HTTPS. База даних і PHP-FPM не публікуються на хості.
Томи `wordpress` і `dbdata` зберігають файли та базу даних.

## Запуск на Ubuntu

1. Встановити Docker Engine, Docker Compose та OpenSSL.
2. Скопіювати `.env.example` у `.env`, задати два різні випадкові паролі.
3. Додати в `/etc/hosts`: `127.0.0.1 serhii-horobets.local www.serhii-horobets.local`.
4. Створити навчальний сертифікат:
   `SITE_DOMAIN=serhii-horobets.local bash renew-certificate.sh`.
5. Перевірити конфігурацію: `docker compose config --quiet`.
6. Запустити: `docker compose up -d`.
7. Відкрити `https://serhii-horobets.local` і завершити встановлення WordPress.

Самопідписний сертифікат не має загальнодоступної довіри. Для перевірки терміналом:
`curl --cacert nginx-conf/certs/site.crt https://serhii-horobets.local/`.
Не додавайте приватний ключ або паролі в Git.

## Перевірки

- `docker compose ps`
- `docker compose exec webserver-horobets nginx -t`
- `curl -I http://serhii-horobets.local/` — очікується 301.
- HTTPS-запит із `--cacert` — сторінка WordPress.
- `docker compose logs --tail 20 webserver-horobets`

## Оновлення навчального сертифіката

`SITE_DOMAIN=serhii-horobets.local bash renew-certificate.sh` оновлює сертифікат,
коли залишилось менш ніж 30 днів, перевіряє Nginx та перечитує конфігурацію.
`--force` запускає тестове оновлення. Після заміни самопідписного сертифіката
клієнту потрібно довіряти новому сертифікату. Це не ACME/Let's Encrypt.

## Зупинення

`docker compose down` зберігає дані томів. Не використовуйте `down -v`,
якщо потрібно зберегти сайт і базу даних.

## Статус виконання

Розгортання та перевірки на Ubuntu-хості виконано. Перевірки у Windows
і Ubuntu-віртуальних машинах ще не завершені; результати не вигадуються.

Автоматична перевірка: сервіс cert-renewer кожні 12 годин перевіряє строк дії, оновлює сертифікат за 30 днів до завершення та надсилає Nginx HUP. Для тесту: створити nginx-conf/certs/force-renew і перезапустити cert-renewer. Контейнер працює без мережі та без Docker socket.

Погоджений кінцевий обсяг: Ubuntu-хост. Розгортання на Windows і у двох ВМ не виконувалось через ресурсні обмеження.
