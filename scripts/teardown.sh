#!/usr/bin/env bash
# Remove only this lab and the host changes made by the playbook.
set -u
cd "$(dirname "$0")/.." || exit 1
read -rp "Delete the lab and its data? (yes/no) " a
[ "$a" = "yes" ] || exit 0
export COMPOSE_FILE=compose/app.yml:compose/monitoring.yml:compose/grafana.yml:compose/logging.yml:compose/alerting.yml:compose/chaos.yml:compose/tls.yml
docker compose down -v
(cd terraform && terraform destroy -auto-approve)
docker image rm lab-app
mountpoint -q /mnt/labdisk && sudo umount /mnt/labdisk
sudo rm -rf /var/tmp/labdisk.img /mnt/labdisk
sudo rm -f /etc/ssh/sshd_config.d/00-hardening.conf /etc/fail2ban/jail.d/sshd.local
sudo systemctl restart ssh
sudo systemctl disable --now fail2ban
sudo ufw disable
sudo userdel -r deploy
echo "Done. Installed packages were left in place."
