# O1 範圍外發現（disposition 一律 defer，不列入 O2）— 2026-10-14

| id | 發現 | 位置 | disposition | 備註 |
|---|---|---|---|---|
| OS-1 | `TODO.md` 第 247 行「README.md 對齊現況」已由 `plans/dropbox-game-bridge-readme-align` 完成（commit `756e092`），該條已過時 | `TODO.md:247` | defer | 本 Contract 不改 `TODO.md`（I-1-6）；本案交付後另案經 `todo-management` skill 處理 |
| OS-2 | `TODO.md` 第 255 行「CHANGELOG.md 補 v1.3.0」的 Notes 寫「磁碟上最新條目仍是 v1.2.0」，實際 v1.3.0 條目已存在；其餘「`$dst` 改 `R:\CloudData`」一項由本案新條目補上 | `TODO.md:255` | defer | 同上，經 `todo-management` 另案 |
| OS-3 | 690e8c4 restructure（`work-script/` 併入 workflow-backup、`archive/v1.0.0/`、三個 `.lnk` 入庫）沒有 CHANGELOG 條目 | O1 F-04 | defer | 目錄搬遷，非腳本行為 |
| OS-4 | v1.3.0 標題日期（2026-08-20）與 wiki:115（2026-08-21）對「2→10 分鐘」的標示不一致 | O1 F-05 | defer | git 無法裁決 |
| OS-5 | `PURPOSE.md` 內容為 2026-07-27 的歷史背景，未檢視是否需更新 | `PURPOSE.md` | defer | 不在本 Contract 範圍；本案前後雜湊必須相同 |
| OS-6 | wiki:115 的「頻率歷程」與 CHANGELOG 日期不一致（同 OS-4），wiki 本身是否要訂正 | `llm-wiki/wiki/game-automation-system.md:115` | defer | wiki 不在 targets |
