import { execFileSync } from 'node:child_process'
import { restoreCache, saveCache } from '@actions/cache'

const scope = process.env.INPUT_SCOPE
const operation = process.env.INPUT_OPERATION
if (!['preview', 'print'].includes(scope) || !['restore', 'save'].includes(operation)) {
  throw new Error('Expected restore/save and preview/print')
}

function python(command, data) {
  const result = execFileSync('python3', ['tools/design_cache.py', command, '--scope', scope], {
    input: JSON.stringify(data), encoding: 'utf8', stdio: ['pipe', 'pipe', 'inherit'],
    maxBuffer: 16 * 1024 * 1024
  })
  return result && JSON.parse(result)
}

// Read the old aggregate snapshot only on cold migration. Never save or delete it.
const legacy = {
  views: ['cad-views-v1-Linux-', ['website/output/cache']],
  colors: ['cad-colors-v1-Linux-', ['website/output/color-cache']],
  print: ['print-files-v2-Linux-', [
    'integration.json', 'handoff.json', 'input', 'result/*.3mf',
    'result/*.json', 'result/*.md', 'result/models'
  ].map(name => 'model-*/**/output/print-toolkit/*/' + name)]
}

const force = scope === 'preview' && process.env.FULL_REBUILD === 'true'
const entries = python(operation === 'restore' ? 'plan' : 'stage')
const suffix = process.env.GITHUB_RUN_ID + '-' + process.env.GITHUB_RUN_ATTEMPT
for (const entry of entries) {
  const exact = entry.prefix + entry.signature + '-'
  const key = exact + suffix
  if (operation === 'restore') {
    if (force) continue
    // Only views and print jobs do their own finer-grained dependency checks.
    const fallback = entry.kind === 'colors' ? [exact] : [exact, entry.prefix]
    entry.matched = await restoreCache([entry.path], key, fallback)
    console.log(entry.design, entry.kind, entry.matched?.startsWith(exact) ? 'matched' : 'check inputs')
  } else {
    const id = await saveCache([entry.path], key)
    if (!(id > 0)) throw new Error('Could not save ' + key)
    console.log('Stored', entry.design, entry.kind, id)
  }
}
if (operation === 'restore') {
  for (const kind of new Set(entries.map(e => e.kind))) {
    if (!force && !entries.some(e => e.kind === kind && e.matched)) {
      const [prefix, paths] = legacy[kind]
      await restoreCache(paths, prefix + 'migration', [prefix])
    }
  }
  python('hydrate', entries)
}
