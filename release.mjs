import { readFileSync, writeFileSync } from 'fs'
import { Releaser } from '@simple-release/core'
import { NpmProject } from '@simple-release/npm'

const CHANGELOG = 'CHANGELOG.md'

const releaser = new Releaser({
  project: new NpmProject({ changelogFile: CHANGELOG }),
})

await releaser.bump({ forcePrivate: true }).run()

// simple-release has no hook to disable linkReferences after readRepository(),
// so we strip markdown links post-generation, keeping plain commit hashes
const content = readFileSync(CHANGELOG, 'utf8')
writeFileSync(CHANGELOG, content
  // strip version compare links: [1.2.3](https://.../compare/...)
  .replace(/\[(\d+\.\d+\.\d+[^\]]*)\]\(https?:\/\/[^)]+\/compare\/[^)]+\)/g, '$1')
  // strip commit links with surrounding parens: ([abc1234](https://.../commit/...))
  .replace(/\s+\(\[[a-f0-9]{7,}\]\(https?:\/\/[^)]+\/commit\/[^)]+\)\)/g, '')
  // strip bare commit hashes: (abc1234)
  .replace(/\s+\([a-f0-9]{7,}\)/g, '')
)

await releaser.commit().tag().run()
