# 比較 llm-wiki 現行運作與 /wiki-save、/wiki-ingest 的運作差異

來源（使用者原話，2026-12-19）：「llm-wiki 依照 /wiki-save /wiki-ingest 運作，我猜會有差異，記錄一個 item 來比較運作差異我讓遠端電腦改 save 和ingest」

## 目的

`llm-wiki`（原在舊備份 repo，2026-12-19 已搬到 agent-knowledge 的 `llm-wiki/`）是舊制 wiki，照它自己的 `.claude/CLAUDE.md` 與 `SCHEMA.md` 運作。現行 `/wiki-save`、`/wiki-ingest` 兩個 skill 另有一套設計。使用者猜兩邊有差異；本 item 記錄差異，之後由使用者讓遠端電腦修改 save 與 ingest 時當依據。

## 現況比較（依兩邊文件，2026-12-19 讀取）

| 面向 | llm-wiki 舊制（`llm-wiki/.claude/CLAUDE.md`、`SCHEMA.md`） | 現行 skill（`wiki-save`、`wiki-ingest`、`wiki-ingest/schema.md`） |
|---|---|---|
| 位置 | `llm-wiki/` 一個資料夾內含 `inbox/`、`sources/`、`wiki/` | 三層分散：raw 在 agent-workspace 的 `00-SNQ-wiki/inbox/`，wiki 在 agent-knowledge 的 `00-SNQ-wiki/wiki/` |
| 與三個 repo 的關係 | 在 agent-knowledge 內（本次搬入） | skill 指向 agent-workspace 與 agent-knowledge；agent-workspace 已不在三個 repo 之列 |
| inbox 檔名／frontmatter | `session-<日期>-<時間>-<topic>.md`；frontmatter 的 `status: raw`、含 `topics`、`cwd` | `session-<YYYYMMDD-HHMMSS>-<topic>.md`；frontmatter `status: inbox` |
| ingest 後 inbox 檔 | 歸檔到 `sources/YYYY-MM-DD-NNN-<slug>/`，並刪除 inbox 原檔 | raw 層唯讀，不搬不刪；是否已 ingest 以 `log.md` 的 `ingest` 事件判斷 |
| 頁面類型 | entity／concept／summary／stub，frontmatter 必有 title/type/tags/created/updated/sources/status | summary／entity／concept 三種，檔名以來源 slug 對應 |
| 交叉引用 | `[[Title]]` 對應 frontmatter `title`，不是檔名 | `[[entity-name]]` 或相對路徑，視渲染環境 |
| 矛盾處理 | 加 `## Contradictions` 段，不默默覆寫 | 沒有對應規則；`schema.md` 明講不採用舊 ingest 臨場自創的規則 |
| index／log 格式 | `wiki/index.md`、`wiki/log.md`；log 行為 `[INGEST] 日期 | file: | archived: | pages:` | `00-SNQ-wiki/index.md`、`log.md`，事件為 ingest／query／lint |
| ingest 後 lint | 舊制規定每次 ingest 後必須立即 lint | `wiki-lint` 是獨立操作；ingest 只跑 `check_links.py` |
| 單次 ingest 動到的頁數 | 沒有規定 | 通常 10–15 頁 |
| save 的內容格式 | 舊 inbox 檔是自由的對話整理 | 固定四段：關鍵問題／結論・決策・解法／長期事實／踩雷 |
| 觸發 | 說「run ingest」「run lint」 | 只在使用者明講時批次跑；save 不觸發 ingest |

## 已知實際落差

- CLAUDE.md 寫的 `00-SNQ-wiki` 公司 wiki，本機 agent-knowledge 沒有該資料夾；wiki-save／wiki-ingest 指向的 `00-SNQ-wiki/` 因此沒有落腳處。個人 `llm-wiki` 與公司 wiki 是兩件事。
- 兩套 skill 的寫入目標是 agent-workspace，但 agent-workspace 不在現行三個 repo 內。
- 舊 inbox 有 54 份、`sources/` 有 192 份、`wiki/` 有 23 頁，格式與現行 skill 的 inbox／log 格式不同，遷移時需決定是轉換還是維持舊制。

## 待辦

1. 使用者讓遠端電腦改 `wiki-save`、`wiki-ingest`（使用者已說明由遠端電腦做）。
2. 修改完成後，回頭重讀兩個 skill，更新上表「現行 skill」欄。
3. 決定 `llm-wiki` 要照新 skill 轉換格式，或保留舊制不動；結論寫回本 item。
4. 查清楚 `wiki-lint`、`wiki-save` 的 `00-SNQ-wiki/` 落腳處，連同 CLAUDE.md「LLM Wiki」段一起對齊。
