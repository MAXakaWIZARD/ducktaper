import { Releaser } from '@simple-release/core'
import { NpmProject } from '@simple-release/npm'

const releaser = new Releaser({
  project: new NpmProject({ changelogFile: 'CHANGELOG.md' }),
  verbose: true,
})

await releaser.bump().run()
await releaser.commit().tag().run()
