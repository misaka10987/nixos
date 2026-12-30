# SFTPGo 与 Samba 用户与目录

## 数据格式

将 `users.nix` 与 Home Manager 模块放在同一目录。用户名和组名分别作为两个属性集的键，成员关系只在用户侧维护。

```nix
{
  users = {
    test-alice = {
      groups = [ "test-group" ];
      quotaBytes = null;
    };
    test-bob = {
      groups = [ "test-group" ];
      quotaBytes = null;
    };
  };
  groups.test-group.quotaBytes = null;
}
```

- `groups` 是组名列表，省略时为空。每个组必须已声明，组名不要重复。
- 可选的 `sshPublicKeys` 是 OpenSSH 公钥字符串列表，默认为空。统一改密见下文。
- `quotaBytes` 预留给个人目录或整个组目录，单位为字节，`null` 表示不限。当前不下发任何上限，仍保留用量统计。
- 用户名和组名须匹配 `[a-z_][a-z0-9_-]*`，不能重名，也不能使用 `public`。

## 目录与权限

实际数据位于 `~/server/data`。启动前检查该目录可写，再创建缺少的子目录。若使用外部磁盘，请先确认已挂载，可写检查不能判断挂载状态。

| 物理子目录      | 登录后路径       | 可读写用户        |
| ---------- | ----------- | ------------ |
| test-alice | /           | test-alice   |
| test-bob   | /           | test-bob     |
| test-group | /test-group | 两位组员         |
| public     | /public     | 所有由此配置初始化的用户 |

每人的根目录是自己的家目录。共享目录通过虚拟挂载呈现，会遮住家目录里的同名内容。组仅用于生成挂载列表，不创建 SFTPGo 原生组。服务以同一宿主用户运行，隔离由 SFTPGo 执行。当前根权限为 `*`，包含普通读写以外的文件操作。

## SFTPGo 启动与更新

Home Manager 在 `~/server/sftpgo` 部署指向 Nix Store 的两个链接。服务配置是 `sftpgo.json`，初始用户与共享目录是 `users.json`。运行时状态保存在 `sftpgo.db`。

启动使用 `--loaddata-mode 1`，只添加缺失的对象。新账户初始没有密码，示例中也没有公钥。请先在 WebAdmin 创建管理员，再使用下文的统一改密命令。普通重启保留密码。

修改声明后先重新部署 NixOS。若服务未重启，可执行 `systemctl --user restart sftpgo.service`。已有账户的组、挂载和公钥不会随导入更新。删除声明也不会撤销已有访问权。单独撤权请直接在 WebAdmin 修改账户。仍在声明中的账户被手动删除后，下次启动会重新创建。

## SFTPGo 手动重置

仅用于上述 SQLite 布局。先应用最新声明，确认配置已生效，并将 WebAdmin 访问限制在可信环境。用运行服务的用户执行 `bash ./reset-sftpgo.sh`，无需 sudo。输入 `RESET` 后，脚本停止用户服务，将数据库及其附属文件移入状态目录下独立的 `backup.*` 目录，再启动服务。

**整个数据库都会重建**，包括管理员、用户密码、手动授权、分享链接和配额统计。数据文件、SSH 主机密钥和 JSON 配置保留。旧目录不会清理，重新使用用户名或组名之前应检查遗留文件。

重启后立即通过 WebAdmin 重建管理员，核对用户和挂载，重新设置密码。已有文件需要重新扫描配额。服务运行不代表所有对象导入成功，可用 `journalctl --user -u sftpgo.service -n 100` 检查日志。

备份含敏感信息，请妥善保管。如需回退，先停止服务，将当前数据库及同名前缀的 WAL、SHM 和 journal 文件另行移走，再将同一次备份中的全部数据库文件一起移回状态目录，最后启动服务。脚本不会自动回滚。

## Samba

Home Manager 以 `nas` 运行 rootless Podman 用户服务。NixOS 启用 Podman 并开放
TCP 10445，不在宿主机创建 SMB 登录账户。镜像由 Nix 构建，启动时按需导入。
用户名最多 31 个字符，不能使用 `root`、`nobody`。用户名和组名均不能使用
`global`、`homes`、`printers`。

首次部署在仓库的 `nixos/` 下运行 `sudo nixos-rebuild switch --flake .#pisces-nixos`。
确认 `~/server/data` 已挂载且可写。以下命令均以 `nas` 登录执行，无需 sudo。

```sh
systemctl --user status samba.service
podman exec nas-samba testparm -s
~/server/nas-passwd test-alice
~/server/nas-passwd test-bob
```

用支持自定义端口的客户端连接，如
`smbclient --client-protection=encrypt -p 10445 //pisces-nixos/public -U test-alice`。
来自 IPv4 私网（RFC 1918）、IPv6 ULA 和 IPv6 链路本地地址的连接，
若目标是 NAS 本机的 TCP 445，防火墙会将其重定向至 10445。
Windows 局域网客户端可直接使用 `\\192.168.1.100\public`（替换为 NAS 的私网地址）。
若客户端使用全球单播 IPv6 地址，即使在同一局域网，也需指定 10445 或改用私网地址。
所有共享均要求 SMB 3.0 或更高版本并强制加密。允许所有 IPv6 来源（含公网），
IPv4 限于本机及 RFC 1918 私网。公网访问还需路由器允许入站 TCP 10445。
个人共享与用户名同名，组共享与组名同名，
空组不发布。容器内通过认证后以 UID 0 读写，映射到宿主机的 `nas`。
SMB 不跟随符号链接，写入不会更新 SFTPGo 配额统计。

## 统一改密

首次设密和后续改密都用 `~/server/nas-passwd <用户名>`。以 `nas` 登录终端，
依次输入有查看和修改用户权限的 SFTPGo 管理员用户名、管理员密码和两次新密码。
脚本使用本机 8080 端口的管理 API，需要管理员允许密码登录，暂不支持二次验证。
新密码最长 72 字节。脚本不保存明文密码。

两套数据库分别保存密码。脚本先读取并更新 SFTPGo 用户，再通过标准输入调用
容器里的 `smbpasswd`。改密期间请勿同时编辑该用户。若第二步失败或请求超时，
修复服务后用同一新密码重试。单独在 WebAdmin 或客户端改密不会自动同步。

Samba 数据库保存在 `~/server/samba`，请妥善备份。删除声明前用
`podman exec nas-samba smbpasswd -x test-alice` 清除凭据，避免复用用户名时旧密码仍有效。
修改 `users.nix` 后重新部署 NixOS，执行 `systemctl --user restart samba.service`
使新名单生效并断开旧会话。已有 SFTPGo 账户仍需在 WebAdmin 单独更新或撤权。
日志可用 `journalctl --user -u samba.service -n 100` 查看。

## SMB 登录失败自动封禁

Samba 将认证失败事件（4625）以 JSON 写入用户服务日志。宿主机 Fail2ban 的
`nas-samba` 规则按来源 IPv6 `/64` 网段计数，10 分钟内累计失败 5 次，封禁整个网段
访问 TCP 10445 一小时（含从 445 重定向的连接）。IPv4 和回环地址不计入。
同一网段内更换地址不会重置计数，其他设备也可能受到影响。
封禁由宿主机防火墙执行，容器不需要网络管理权限。

应用 NixOS 配置后，以 `nas` 执行 `systemctl --user restart samba.service`。
从另一台使用 IPv6 的设备输入一次错误密码，再在宿主机管理员终端检查：

```sh
sudo journalctl _SYSTEMD_USER_UNIT=samba.service SYSLOG_IDENTIFIER=nas-samba-audit-64 -n 20 -o cat
sudo fail2ban-client status nas-samba
```

确认 `remoteAddress` 中的 IPv6 是客户端真实地址（最后一个冒号后是端口），
并检查失败计数是否增加。客户端可能自动重试，一次输入可能产生多条失败记录。
若误封，使用实际网段替换示例网段手动解封：

```sh
sudo fail2ban-client set nas-samba unbanip 2001:db8::/64
```
