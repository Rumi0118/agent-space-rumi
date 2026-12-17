# README.md 部署形式說法更正（`.skl` 打包部署 → 資料夾模式部署）

**狀態**：文件改動已完成，驗證結果見 Contract 檔尾 Evidence（`/project-run` Contract `plans/gf2-readme-deploy-folder-mode`，QA 第 2 輪核准）
**完成日期**：2026-10-15

## 起因

使用者 2026-10-15 再次要求「`/project-run 再選一個有把握的項目處理`」。選定的項目：`gf2/README.md` 第 9 行現行職責描述把「`.skl` 打包部署」列為本專案的維護範圍，與實際不符。它是前一個 Contract `plans/gf2-project-md-deploy-folder-mode` 登記為 F-6 defer 的項目（證據已齊：該 Contract 的 O1 活實況、`agent/PROJECT.md:101` 已改好的現行說法）。只動 1 行文件，不動 `.py`、不影響執行中的行程。

本 Contract 的 F-編號獨立於前一個 Contract：前一個 Contract 的 F-6 即本次 O2 的修正對象（`README.md:9`）；本 Contract 的 F-6 是 `archive/**` 歷史副本。

## O1 活實況（改動前，2026-10-15 實測）

- `SKL\GF2.bat`、`Bahamut.bat`、`Ankulua.bat`、`Nikke.bat`、`PokeCard.bat` 五支第 2 行都是 `runsikulix.cmd" -r ..\<Name>.sikuli`（資料夾模式；行內 `cmd` 與 `-r` 之間有引號，字面樣式 `runsikulix.cmd -r` grep 為 0 命中）。
- `game-scheduler.ps1` 內 `.skl` 出現 0 次；`GF2 = Join-Path $SKLDir "GF2.bat"`（:68）。
- `SKL\*.bat`、`game-scheduler\*.ps1` 內沒有任何檔引用 `GF2.skl`（0 檔）。
- `SKL\GF2.skl` 仍存在（1451801 bytes，mtime 2026-07-21 01:17），但不在任何執行路徑上。
- 工作區 `GF2.sikuli/GF2.py` 就是部署版，存檔後下次啟動生效。
- O1 `checked` = 48（(a)1＋(b)35＋(c)5＋(d)3＋(e)4），計數與 Contract 預期全部相符，無差異；(b) 35 列逐列分類為 fix 1、defer 2、accept 32。原始輸出與逐列分類在 `plans/gf2-readme-deploy-folder-mode/evidence/O1-raw.txt`、`O1-audit.md`。

## 改了哪一處（只動 `README.md`，1 行；全檔維持 LF，24 行不增不減）

第 9 行：「`.skl` 打包部署」改為「資料夾模式部署（`SKL\GF2.bat` 直接跑 `GF2.sikuli`，不打包 `.skl`；2026-10-15 實測）」。該行其餘文字原樣保留，其餘 23 行逐行與改動前相同（`diff` 無輸出）。

## F-1～F-6 disposition

| ID | 內容 | disposition |
|---|---|---|
| F-1 | `agent/PROJECT.md:20` 同格「排隊不 skip」機制歸屬不精確（見下方重新分類） | defer（需另一個 Contract 精確改寫機制歸屬） |
| F-2 | `agent/AGENT.md` P1（:20）「不要重打包 `.skl`」與 P2（:21）「打包衝突」字面 | defer（硬性規則檔，P1 字面在資料夾模式下無害） |
| F-3 | `skills/game-sikulix-index/SKILL.md` 整檔 `.skl` 說法（:98–100 `Ankulua.skl`／`Bahamut.skl`／`PokeCard.skl`、:150 `git add … GF2.skl`） | defer（共享 skill，不在本專案管轄） |
| F-4 | `llm-wiki/wiki/game-automation-system.md:605` 歷史敘述 | accept（描述封存當時狀況） |
| F-5 | `SKL\GF2.skl` 檔案殘留 | accept（不刪、不動） |
| F-6 | `archive/2026-09-17-old-storage-style/INDEX.md:20` 與 `RESUME.md`、`archive/2026-09-20-item-split/**` 的 `.skl` 說法 | accept（封存的歷史副本，不改） |

審核中無其他新發現。

## F-1 重新分類說明

前一個 Contract 的 item（`items/done-project-md-deploy-folder-mode.md`）稱 `PROJECT.md` 第 20 行同格「排隊不 skip」過期（理由：game-scheduler v1.4.0 已移除排隊層）。本次重新核對：

- 排程器沒有排隊層屬實：`game-scheduler.ps1` :90–91 註解寫明「scheduler 的唯一守門職責：同一個專案不要被重複啟動」「『等鎖』由各遊戲腳本自己的 `common.Semaphore(..., "wait")` 負責，scheduler 不介入」；:93 `Test-GameRunning`；:227–228 `Test-GameRunning` 為真時記 `skip: already running`。
- 但 GF2 腳本自己在 `RemoteRun_lock` 等待：`libs/common.py:608` `Semaphore(..., "wait")` 是 `while os.path.exists(...)` 每 60 秒輪詢、無 timeout，`GF2.py:753` 呼叫之；`items/done-livingroom-operations-room-claim-force-break-rerun.md:12` 記錄 10-02 05:03:57 觸發後在 `RemoteRun_lock` 排隊約 55 分鐘。
- 結論：「semaphore 忙時排隊」在行為上大致成立，只是機制歸屬（排程器 vs 腳本）寫得不精確，所以是「機制歸屬不精確」而不是「行為錯誤」。仍登記 defer，需另一個 Contract 精確改寫；前一個 item 檔不修改，由本 item 記錄重新分類。

## 已知殘餘風險（accept）

- `README.md` 其餘行（含 frontmatter `description`）未逐行重新校對，只處理第 9 行。
- 之後若又有人改回 `.skl` 打包流程，文件會再次與實際不符；改寫處已標註「2026-10-15 實測」以便日後比對。
- 本次只改文件，沒有遊戲畫面可驗證，也沒有任何程式碼行為變動。
