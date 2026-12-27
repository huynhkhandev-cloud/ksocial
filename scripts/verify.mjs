#!/usr/bin/env node
// Pre-push gate: API check+test, then web lint, typecheck, tests and production build.
import { spawnSync } from 'node:child_process'
import { existsSync } from 'node:fs'
import { homedir } from 'node:os'
import { join } from 'node:path'

const bloodBin = join(homedir(), '.blood', 'bin')
const env = { ...process.env, PATH: `${bloodBin}:${process.env.PATH}` }

function run(label, command, args, cwd = '.') {
  console.log(`\n▶ ${label}`)
  const result = spawnSync(command, args, { cwd, env, stdio: 'inherit' })
  if (result.error?.code === 'ENOENT') {
    console.error(`✖ ${label}: "${command}" not found`)
    process.exit(1)
  }
  if (result.status !== 0) {
    console.error(`✖ ${label} failed`)
    process.exit(result.status ?? 1)
  }
}

const hasBlood = spawnSync('blood', ['--version'], { env }).status === 0
if (hasBlood) {
  run('API: blood check', 'blood', ['check'], 'api')
  run('API: blood test', 'blood', ['test'], 'api')
} else if (process.env.SKIP_API !== '1') {
  console.error('✖ Blood toolchain not found (expected in ~/.blood/bin). Install it, or run with SKIP_API=1 to skip the API gate.')
  process.exit(1)
} else {
  console.warn('⚠ SKIP_API=1: API gate skipped')
}

if (!existsSync('node_modules')) run('Install web dependencies', 'npm', ['ci'])
run('Web: lint', 'npm', ['run', 'lint'])
run('Web: typecheck', 'npm', ['run', 'typecheck'])
run('Web: tests', 'npm', ['test'])
run('Web: build (app + console)', 'npm', ['run', 'build'])
console.log('\n✔ All pre-push checks passed')
