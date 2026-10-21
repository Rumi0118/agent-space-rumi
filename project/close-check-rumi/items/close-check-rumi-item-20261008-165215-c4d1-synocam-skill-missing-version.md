# synocam-test-env/SKILL.md frontmatter 缺 version（asset-set 規格不符）

## 現象

- 2026-10-08 修正斷開連結（agent-knowledge c7388d4）時發現 `agent-knowledge/automation-synoci/synocam-test-env/SKILL.md` 的 frontmatter 沒有 `version`，但 asset-set 規定 SKILL 必須有 version、每次修改都升版。該次修改只在 CHANGELOG 記 v1.0.1。
- 已記為 asset-maintenance 專案範圍外事項，尚未開 item；asset-maintenance 的 agent-knowledge 資產規格稽核也還沒涵蓋這類欠缺。

重驗方式：`head -12 automation-synoci/synocam-test-env/SKILL.md`（檔案有 BOM）看 frontmatter 是否已有 `version`；對照 CHANGELOG 最新版本是否一致。

## 為什麼 agent 不能直接處理

補 version 要決定起始版本號（與 CHANGELOG v1.0.1 對齊與否）且是對 agent-knowledge 的另一次內容修改，agent-knowledge 的 commit／push 需使用者要求；本輪使用者已關閉視窗無法回覆。

## 建議下一步

用 `/project-run` 開 item（Tier 3）：frontmatter 補 `version: 1.0.1`、對齊 CHANGELOG，保留 BOM，再順帶檢查 agent-knowledge 其他資產是否也缺 version。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: local path not portable
```
