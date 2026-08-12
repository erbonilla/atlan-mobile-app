import { mkdir, readdir, rename, writeFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import path from 'node:path'

const projectRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const distDir = path.join(projectRoot, 'dist')
const clientDir = path.join(distDir, 'client')
const serverDir = path.join(distDir, 'server')

await mkdir(clientDir, { recursive: true })

for (const entry of await readdir(distDir)) {
  if (entry === 'client' || entry === 'server' || entry === '.openai') continue
  await rename(path.join(distDir, entry), path.join(clientDir, entry))
}

await mkdir(serverDir, { recursive: true })
await writeFile(
  path.join(serverDir, 'index.js'),
  `export default {
  async fetch(request, env) {
    const response = await env.ASSETS.fetch(request)

    if (
      response.status === 404 &&
      request.method === 'GET' &&
      request.headers.get('accept')?.includes('text/html')
    ) {
      return env.ASSETS.fetch(new URL('/index.html', request.url))
    }

    return response
  },
}\n`,
)
