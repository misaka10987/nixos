#!/usr/bin/env -S bun run

// Keep administrator credentials and passwords on the loopback connection.
process.env.NO_PROXY = process.env.no_proxy = '127.0.0.1'
const api = 'http://127.0.0.1:8080/api/v2'
const container = 'nas-samba'

function ask(label: string, visible = false): string {
  const result = Bun.spawnSync(
    ['systemd-ask-password', '-n', visible ? '--echo=yes' : '--echo=no', label],
    { stdin: 'inherit', stdout: 'pipe', stderr: 'inherit' },
  )
  const value = result.stdout.toString()
  if (!result.success || !value || /[\r\n\0]/.test(value)) {
    throw new Error('输入已取消或无效。')
  }
  return value
}

async function request(path: string, authorization: string, body?: object) {
  const response = await fetch(api + path, {
    method: body ? 'PUT' : 'GET',
    headers: {
      Authorization: authorization,
      'Content-Type': 'application/json',
    },
    body: body ? JSON.stringify(body) : undefined,
    redirect: 'error',
    signal: AbortSignal.timeout(15000),
  }).catch(() => {
    throw new Error(
      '无法确认 SFTPGo 请求结果，请检查本机 8080 端口和服务日志。',
    )
  })
  if (!response.ok) {
    throw new Error(
      `SFTPGo ${path} 返回 HTTP ${response.status}，请检查账户、权限和密码策略。`,
    )
  }
  return response
}

async function main() {
  const username = Bun.argv[2]
  if (
    Bun.argv.length !== 3 ||
    !username ||
    !/^[a-z_][a-z0-9_.-]*$/.test(username)
  ) {
    throw new Error('用法：~/server/nas-passwd <用户名>')
  }
  if (!process.stdin.isTTY) throw new Error('请在交互式终端运行。')

  // Check the running image, which may lag behind users.nix until restart.
  const check = Bun.spawnSync([
    'podman',
    'exec',
    container,
    'id',
    '-u',
    username,
  ])
  if (
    !check.success ||
    Number(check.stdout.toString()) < 1000 ||
    username === 'nobody'
  ) {
    throw new Error(
      '请确认 Samba 容器已启动，且用户已在 users.nix 中声明并部署。',
    )
  }

  const admin = ask('SFTPGo 管理员用户名', true)
  const secret = ask('SFTPGo 管理员密码')
  const basic = Buffer.from(`${admin}:${secret}`).toString('base64')
  const token = (await (await request('/token', `Basic ${basic}`)).json()) as {
    access_token?: string
  }
  if (!token.access_token) throw new Error('未收到 SFTPGo 管理员令牌。')

  const password = ask(`${username} 的新密码`)
  if (Buffer.byteLength(password) > 72)
    throw new Error('bcrypt 密码不能超过 72 字节。')
  if (password !== ask('再次输入新密码'))
    throw new Error('两次密码不一致，未修改。')

  // SFTPGo PUT replaces the entire record. Read it immediately before writing.
  const auth = `Bearer ${token.access_token}`
  const path = `/users/${username}`
  const user = (await (await request(path, auth)).json()) as {
    username: string
  }
  if (user.username !== username)
    throw new Error('SFTPGo 返回的用户名不匹配，未修改。')
  await request(path, auth, { ...user, password })

  try {
    const updated = Bun.spawnSync(
      ['podman', 'exec', '-i', container, 'smbpasswd', '-s', '-a', username],
      { stdin: Buffer.from(`${password}\n${password}\n`), stderr: 'inherit' },
    )
    if (!updated.success) throw new Error()
  } catch {
    throw new Error(
      'SFTPGo 已更新，Samba 更新失败。修复后请用相同的新密码重新运行。',
    )
  }
  console.log(`${username} 的 SFTPGo 和 Samba 密码已更新。`)
}

main().catch((error) => {
  console.error(error.message)
  process.exitCode = 1
})
