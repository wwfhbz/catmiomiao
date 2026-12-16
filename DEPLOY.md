# 猫猫旅店 RC6 · 手机网页版

静态站点只需 public/index.html。主站 https://cat.gmgnclaw.com/ 使用正式网页规则。测试地址 https://cat.gmgnclaw.com/?demo=1 使用单独存档，提供可取消的 5 秒模拟奖励，无真实广告或收入。HTTP 和 HTTPS 的浏览器存档不互通，请优先完成证书配置再分享。

## 腾讯云 Lighthouse

1. 在阿里云 gmgnclaw.com 的 DNS 中确认主机记录 cat 指向运行 Nginx 的服务器公网 IPv4，检查是否有冲突记录。确认服务器允许 TCP 80/443。未核实冲突用途时不要覆盖已有记录。
2. 在目标 Linux 服务器执行下列命令。如使用下载包，可直接将 meow-inn.sh 上传到 OrcaTerm 登录后的主目录，运行 sudo bash ~/meow-inn.sh，跳到第 3 步。

```bash
git clone https://github.com/wwfhbz/catmiomiao.git
cd catmiomiao
sudo bash deploy/install.sh
```

私有库需要先配置只读凭据，SSH 部署密钥方式可使用 git@github.com:wwfhbz/catmiomiao.git。

3. 确认使用系统 Nginx 并加载 /etc/nginx/conf.d/*.conf。脚本对已有域名或不受管理的同名文件停止操作。仅新增 meow-inn.conf、/var/www/meow-inn 下站点文件和运行锁。校验响应内容后完成本机 HTTP 安装。公网 DNS 生效且安装了 Certbot 后，运行 sudo bash deploy/https.sh；单文件包使用 sudo bash ~/meow-inn.sh https。按提示完成证书申请和授权，检查服务器的证书续订定时器。
4. 手机用蜂窝网络访问正式 HTTPS 网址，验证首页、触摸、刷新续关、声音和返回。若使用宝塔、容器或其他网关，改为由现有管理面板新建独立站点，上传 public/index.html 并绑定证书，不要重复安装 Nginx。

## 更新

在已克隆仓库中运行 git pull --ff-only origin main && sudo bash deploy/install.sh。脚本使用内容哈希目录和符号链接切换，保留旧版本。若需要回退，在单独目录检出曾验证的提交后执行相同的安装命令。不要在未知分支上运行部署脚本。
