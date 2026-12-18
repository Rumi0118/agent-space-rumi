# O1 findings（m＝2，含 F-0）

| id | location | issue | disposition |
|---|---|---|---|
| F-0 | `llm-wiki/.claude/CLAUDE.md` Ingest 段（第 17–57 行）9 個單位 | S1 命中數為 0：Ingest SOP 的 Step 1–4 沒有任何一處要求或提到 Lint，Lint 只是獨立的 `## Operation: Lint`（第 59 行起） | **fix**（驅動 O2：在 Step 3 迴圈與 Step 4 之間加強制 Lint 說明） |
| F-1 | `llm-wiki/wiki/log.md` 第 96–99 行 | 最後一筆 `[LINT]`（第 95 行，2026-08-27）之後有 4 筆 `[INGEST]`（2026-09-02、09-08、09-09 兩筆），其後沒有 `[LINT]` 紀錄 | **defer**（實際跑 Lint 是另一個 operation，會往 `log.md` 追加 `[LINT]` 行，本案不做；於 `/project-run` 回報中交使用者裁示） |

S3 無 finding（21 頁全部出現在 `index.md`，orphans＝0；見 `O1_orphans.md`）。

fix 型 finding 只有 F-0，N＝1。
