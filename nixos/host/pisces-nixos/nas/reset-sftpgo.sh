#!/usr/bin/env bash
set -euo pipefail
umask 077
state="$HOME/server/sftpgo"
unit=sftpgo.service
cd "$state"
[[ -r users.json && -r sftpgo.json && -f sftpgo.db && -w "$HOME/server/data" ]] || {
  echo '缺少配置、数据库或可写的数据目录，已取消。' >&2
  exit 1
}
[[ $(systemctl --user show "$unit" -p WorkingDirectory --value) == "$state" ]] || exit 1
echo "将重置 $state/sftpgo.db，包括管理员、密码、分享链接及所有账户。"
echo '保留实际文件。请先限制 WebAdmin 访问，重启后立即重建管理员。'
read -r -p '输入 RESET 确认：' answer
[[ $answer == RESET ]] || exit 0
backup=$(mktemp -d "$state/backup.XXXXXXXX")
echo "原数据库备份目录：$backup"
systemctl --user stop "$unit"
trap 'echo "重置中断，请检查服务及备份：$backup" >&2' ERR
for file in sftpgo.db sftpgo.db-wal sftpgo.db-shm sftpgo.db-journal; do
  if [[ -e $file ]]; then
    mv -- "$file" "$backup/"
  fi
done
systemctl --user start "$unit"
systemctl --user is-active "$unit"
echo '请立即重建管理员，核对导入结果并设置用户密码。'
