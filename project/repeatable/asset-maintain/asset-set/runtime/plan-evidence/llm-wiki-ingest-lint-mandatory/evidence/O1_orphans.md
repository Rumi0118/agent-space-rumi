# O1 S3: wiki 頁 vs index.md

迴圈：`for f in $(ls llm-wiki/wiki/*.md | grep -v "/index.md$\|/log.md$"); do grep -q -F "($(basename $f))" llm-wiki/wiki/index.md; done`

| page | in index |
|---|---|
| backup-system.md | yes |
| balcony-succulent-system.md | yes |
| claude-tool-rules.md | yes |
| claude-workflow-rules.md | yes |
| commute-weather-system.md | yes |
| creditcard-statement-sync.md | yes |
| dropbox-sync-layer.md | yes |
| fishtank-system.md | yes |
| fitness-baseline.md | yes |
| game-automation-system.md | yes |
| gemini-cli-system.md | yes |
| home-infrastructure.md | yes |
| ipad-todo-app.md | yes |
| memory-and-skill-system.md | yes |
| permission-lifecycle.md | yes |
| pic-click-migration.md | yes |
| qa-execution-mode.md | yes |
| session-lifecycle-system.md | yes |
| stock-query-system.md | yes |
| todo-management-system.md | yes |
| wiki-save-skill.md | yes |

units=21 orphans=0
