import assert from "node:assert/strict"
import { spawn, execFileSync } from "node:child_process"
import { createServer } from "node:http"
import { once } from "node:events"
import { setTimeout as delay } from "node:timers/promises"
import { readFileSync, writeFileSync, unlinkSync, existsSync } from "node:fs"
import { join } from "node:path"
import { fileURLToPath } from "node:url"

const app = process.argv[2]
const cli = fileURLToPath(new URL("../exe/spin-react", import.meta.url))
const packagePath = join(app, "package.json")
const lockPath = join(app, "package-lock.json")
const markerPath = join(app, "prepared")
const original = JSON.parse(readFileSync(packagePath, "utf8"))

const backend = createServer((request, response) => {
  response.setHeader("Content-Type", "application/json")
  response.end(JSON.stringify({ path: request.url }))
})
backend.listen(0, "127.0.0.1")
await once(backend, "listening")
const target = `http://127.0.0.1:${backend.address().port}`

async function check(manager) {
  const portProbe = createServer()
  portProbe.listen(0, "127.0.0.1")
  await once(portProbe, "listening")
  const port = portProbe.address().port
  await new Promise(resolve => portProbe.close(resolve))

  const pkg = {
    ...original,
    packageManager: manager === "npm" ? "npm@10.0.0" : "pnpm@12.18.0",
    scripts: { ...original.scripts, predev: 'node -e "require(\'node:fs\').writeFileSync(\'prepared\', \'ok\')"' },
  }
  writeFileSync(packagePath, JSON.stringify(pkg, null, 2) + "\n")
  if (manager === "npm") writeFileSync(lockPath, "{}\n")

  execFileSync("ruby", [cli, "init", app, "--backend-url", target], { stdio: "inherit" })
  const args = manager === "npm" ? ["run", "dev:road", "--", "--port", String(port)] :
    ["run", "dev:road", "--port", String(port)]
  const child = spawn(manager, args, {
    cwd: app,
    env: { ...process.env, BACKEND_URL: target },
    detached: true,
    stdio: ["ignore", "pipe", "pipe"],
  })
  let log = ""
  child.stdout.on("data", data => { log += data })
  child.stderr.on("data", data => { log += data })

  try {
    let response
    for (let attempt = 0; attempt < 100; attempt++) {
      if (child.exitCode !== null) throw new Error(log)
      try {
        response = await fetch(`http://127.0.0.1:${port}/api/probe`)
        if (response.ok) break
      } catch {}
      await delay(100)
    }
    assert.ok(response?.ok, log)
    assert.deepEqual(await response.json(), { path: "/api/probe" })
    const existing = await fetch(`http://127.0.0.1:${port}/items/1`)
    assert.deepEqual(await existing.json(), { path: "/items/1" })
    const home = await fetch(`http://127.0.0.1:${port}/`)
    assert.match(await home.text(), /Bookstore/)
    if (manager === "npm") assert.equal(readFileSync(markerPath, "utf8"), "ok")
    console.log(`${manager}: existing config, Road proxy and dev script verified`)
  } finally {
    if (child.exitCode === null) {
      process.kill(-child.pid, "SIGTERM")
      await once(child, "exit")
    }
    if (existsSync(markerPath)) unlinkSync(markerPath)
    if (existsSync(lockPath)) unlinkSync(lockPath)
    unlinkSync(join(app, "vite.spin-react.config.mjs"))
    writeFileSync(packagePath, JSON.stringify(original, null, 2) + "\n")
  }
}

try {
  await check("pnpm")
  await check("npm")
} finally {
  await new Promise(resolve => backend.close(resolve))
}
