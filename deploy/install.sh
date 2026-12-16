#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
sha256sum -c SHA256SUMS
if [[ ${1:-} == check ]]; then exit 0; fi
[[ $EUID == 0 ]] || { echo '请使用 sudo bash deploy/install.sh'; exit 1; }
domain=cat.gmgnclaw.com
root=/var/www/meow-inn
conf=/etc/nginx/conf.d/meow-inn.conf
for cmd in nginx curl flock; do command -v "$cmd" >/dev/null || { echo "缺少 $cmd，未改动站点"; exit 1; }; done
exec 9>/run/meow-inn-deploy.lock
flock -n 9
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
nginx -T >"$work/nginx"
grep -Eq '^[[:space:]]*include[[:space:]]+(/etc/nginx/)?conf.d/\*\.conf;' "$work/nginx" || { echo 'Nginx 未加载 conf.d，请先检查目录'; exit 1; }
if [[ -e $conf || -L $conf ]]; then
 [[ ! -L $conf ]] && grep -qx '# Managed by meow-inn' "$conf" || { echo '已有其他配置，停止'; exit 1; }
 cp -p "$conf" "$work/before"
elif grep -E '^[[:space:]]*server_name ' "$work/nginx" |grep -F "$domain" >/dev/null; then
 echo '该域名已绑定，请检查现有配置'; exit 1
fi
if [[ -e $root && ! -f $root/.meow-inn ]]; then echo '目录已占用'; exit 1; fi
install -d -m755 "$root" "$root/releases" "$root/acme"
touch "$root/.meow-inn"
tag=$(sha256sum SHA256SUMS|cut -c1-20)
dest="$root/releases/$tag"
install -d -m755 "$dest"
files=(index.html health.html cover.jpg sea.jpg lobby.mp3)
for file in "${files[@]}"; do
 install -m644 "public/$file" "$dest/$file.tmp"
 mv -f "$dest/$file.tmp" "$dest/$file"
done
prev=$(readlink "$root/current" || true)
switch(){ ln -sfn "$1" "$root/.next"; mv -Tf "$root/.next" "$root/current"; }
restore(){
 trap - ERR
 if [[ -f $work/before ]]; then cp -p "$work/before" "$conf"; else rm -f "$conf"; fi
 if [[ $prev ]]; then switch "$prev"; else rm -f "$root/current"; fi
 nginx -t && nginx -s reload
 echo '检查失败，已尝试恢复原站点'; exit 1
}
trap restore ERR
switch "$dest"
cert=/etc/letsencrypt/live/$domain
tls=0
if [[ -s "$cert/fullchain.pem" && -s "$cert/privkey.pem" ]]; then tls=1; fi
if [[ -e "$work/before" && $tls == 0 ]] && grep -q 'listen 443' "$work/before"; then echo '原证书不可用，停止'; restore; fi
{
 echo '# Managed by meow-inn'
 echo "server { listen 80; server_name $domain;"
 echo " location ^~ /.well-known/acme-challenge/ { root $root/acme; }"
 if [[ $tls == 1 ]]; then
 echo " location / { return 301 https://$domain\$request_uri; } }"
 echo "server { listen 443 ssl; server_name $domain;"
 echo " ssl_certificate $cert/fullchain.pem; ssl_certificate_key $cert/privkey.pem;"
 fi
 echo " root $root/current; index index.html; charset utf-8;"
 echo ' add_header Cache-Control "no-cache";'
 echo ' location / { try_files $uri $uri/ =404; } }'
} > "$work/site"
install -m644 "$work/site" "$conf"
nginx -t
nginx -s reload
scheme=http;port=80
if [[ $tls == 1 ]]; then scheme=https;port=443; fi
verify_site(){
 local file path
 for file in "${files[@]}"; do
  path=$file
  if [[ $file == index.html ]]; then path=''; fi
  curl --noproxy '*' -fsS --max-time 5 --resolve "$domain:$port:127.0.0.1" "$scheme://$domain/$path" -o "$work/served" || return 1
  cmp -s "public/$file" "$work/served" || return 1
 done
}
for attempt in 1 2 3 4 5; do
 sleep 1
 if verify_site; then
  trap - ERR
  echo "本机站点校验成功 $scheme://$domain/ 版本 $tag"
  if [[ $tls == 0 ]]; then echo "待解析和端口 80 验证后，运行 sudo bash deploy/https.sh"; fi
  exit 0
 fi
done
restore
