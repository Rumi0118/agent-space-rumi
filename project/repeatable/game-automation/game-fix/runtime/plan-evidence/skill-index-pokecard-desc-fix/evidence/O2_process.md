# O2 (b) 流程合規（2026-10-15）

scratchpad：`<USER-HOME>\AppData\Local\Temp\claude\C--ClaudeCode\8f9207fe-4cbc-4a32-8223-61a6122947a7\scratchpad\`

| 步驟 | 命令（全文） | 結果 |
|---|---|---|
| 複製 SKILL staging | `cp skills/game-sikulix-index/SKILL.md skill-staging.md` | sha256 `0f951a27…fefe`（等於基準） |
| 複製 TODO staging（新複製，非沿用） | `cp TODO.md todo-staging.md` | sha256 `0d7f11d9…016d`（等於基準） |
| 第 5 行 | `perl -i -pe 's/v1\.3\.4\r$/v1.3.5\r/ if $.==5' skill-staging.md` | rc=0 |
| 第 52 行 | `perl -i -pe 'BEGIN{open F,"<","line52.txt";local $/;$n=<F>;$n=~s/[\r\n]+$//} $_="$n\r\n" if $.==52' skill-staging.md`（`line52.txt` 由 Write 工具寫成，內容見 `O1`／Contract (e)） | rc=0；改後 staging sha256 `825be0be…ecc` |
| TODO 第 120 行 | `{ sed -n '1,119p' todo-staging.md; cat line120.txt; sed -n '121,$p' todo-staging.md; } > todo-staging2.md`（`line120.txt` 由 Write 工具寫成：UTF-8 無 BOM、LF 結尾、CR=0） | 改後 staging2 sha256 `4e1aeb44…cd9d` |
| 守門寫回 | 見 `O2_guard.txt`（兩條命令各先比 sha256 再 `cp`） | 寫回後 `sha256sum` 等於各自 staging |

未對 `TODO.md`、`SKILL.md` 使用 Edit／Write 工具；未使用 `sed -i`；中文新行未經 powershell.exe。
