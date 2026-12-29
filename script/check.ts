#!/usr/bin/env -S bun run

import { readdir } from 'node:fs/promises'

const main = async () => {
  const hosts = await readdir('./nixos/host')

  for (const host of hosts) {
    console.info('Building', host)

    const cmd = Bun.spawn([
      'nixos-rebuild',
      '--flake',
      `./nixos#${host}`,
      'dry-build',
    ])

    const status = await cmd.exited

    if (status !== 0) {
      throw new Error(`Build failed for ${host}`)
    }
  }

  console.info('All builds succeeded')
}

await main()
