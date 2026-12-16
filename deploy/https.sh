#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
[[ $EUID == 0 ]]
domain=cat.gmgnclaw.com
command -v certbot >/dev/null || { echo '请先在服务器安装 Certbot'; exit 1; }
test -f /var/www/meow-inn/.meow-inn
if [[ ! -f /etc/letsencrypt/live/$domain/fullchain.pem ]]; then
 certbot certonly --webroot -w /var/www/meow-inn/acme -d "$domain" --cert-name "$domain" --deploy-hook 'nginx -t && nginx -s reload'
fi
bash deploy/install.sh
