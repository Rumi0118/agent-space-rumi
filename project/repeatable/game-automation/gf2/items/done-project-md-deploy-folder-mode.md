# PROJECT.md 部署形式說法更正（`.skl` 重打包 → 資料夾模式）

**狀態**：文件改動已完成，驗證結果見 Contract 檔尾 Evidence（`/project-run` Contract `plans/gf2-project-md-deploy-folder-mode`，QA 第 3 輪核准）
**完成日期**：2026-10-15

## 起因

使用者 2026-10-15 要求「`/project-run 再選一個有把握的項目處理`」。選定的項目：`agent/PROJECT.md` 裡「部署 = `SKL\GF2.skl`」的說法與實際不符（前一個 Contract `plans/gf2-dispatch-click-frame-and-capturepic-path` 的 F-5 已登記為 defer，`plans/gf2-market-weekfree-tier-selected-check` 第 24 行早已採同一結論）。只動文件，不動 `.py`、不影響執行中的行程。

## O1 活實況（改動前，2026-10-15 實測）

- `SKL\GF2.bat`、`Bahamut.bat`、`Ankulua.bat`、`Nikke.bat`、`PokeCard.bat` 五支都是 `runsikulix.cmd -r ..\<Name>.sikuli`（資料夾模式）。
- `game-scheduler.ps1` 內 `.skl` 出現 0 次；`GF2 = Join-Path $SKLDir "GF2.bat"`（:68）。
- `SKL\*.bat`、`game-scheduler\*.ps1` 內沒有任何檔引用 `GF2.skl`（0 檔）。
- `SKL\GF2.skl` 仍存在（1451801 bytes，mtime 2026-07-21 01:17），但不在任何執行路徑上。
- 工作區 `GF2.sikuli/GF2.py` 就是部署版，存檔後下次啟動生效。
- O1 `checked` = 27（(a)2＋(b)14＋(c)5＋(d)2＋(e)4），計數與 Contract 預期全部相符，無差異；原始輸出與逐列分類在 `plans/gf2-project-md-deploy-folder-mode/evidence/O1-raw.txt`、`O1-audit.md`。

## 改了哪三處（只動 `agent/PROJECT.md`，3 行；全檔維持 CRLF，139 行不增不減）

1. 第 20 行（「觸發」列）：`→ SKL\GF2.skl` 改為 `SKL\GF2.bat`（`runsikulix.cmd -r ..\GF2.sikuli`，資料夾模式；2026-10-15 實測）；同格後半「；每日一次，semaphore 忙時**排隊不 skip**」原樣保留。
2. §5 第 3 步（原第 101 行）：「`Compress-Archive` 重打包覆蓋 `SKL\GF2.skl`」改為說明不需重打包——`SKL\GF2.bat` 直接跑 `GF2.sikuli`，工作區 `GF2.py` 即部署版，存檔後下次啟動生效；`SKL\GF2.skl`（2026-07-21 之後未更新）不在執行路徑上，不要重打包（2026-10-15 實測）。
3. §5 第 4 步（原第 102 行）：「解壓驗證內容正確」改為「確認改動：`git diff` 只含預期行」，並註明舊的解壓驗證已隨 `.skl` 不再使用而取消。

§5 步驟編號 1–7 不變，其餘 136 行逐行與改動前相同。

## F-1～F-6 disposition

| ID | 內容 | disposition |
|---|---|---|
| F-1 | `PROJECT.md:20` 同格「排隊不 skip」過期（game-scheduler v1.4.0 已移除排隊層） | defer（本次刻意保留原字樣，另案處理） |
| F-2 | `agent/AGENT.md` P1「不要重打包 `.skl`」與 P2「打包衝突」字面 | defer（硬性規則檔，字面無害） |
| F-3 | `skills/game-sikulix-index/SKILL.md` 整檔 `.skl` 說法（:98–100 `Ankulua.skl`／`Bahamut.skl`／`PokeCard.skl`、:150 `git add … GF2.skl`） | defer（共享 skill，不在本專案管轄） |
| F-4 | `llm-wiki/wiki/game-automation-system.md:605` 歷史敘述 | accept（描述封存當時狀況） |
| F-5 | `SKL\GF2.skl` 檔案殘留 | accept（不刪、不動） |
| F-6 | `gf2/README.md:9`「`.skl` 打包部署」現行職責描述 | defer（後續獨立項目；`archive/2026-09-17-old-storage-style/INDEX.md:20` 同文是歷史副本，accept） |

## 已知殘餘風險（accept）

- `PROJECT.md` 頂部「所有數字以 2026-08-28 校對為準」不因本次更正而重新校對。
- 之後若又有人改回 `.skl` 打包流程，文件會再次與實際不符；改寫處已標註「2026-10-15 實測」以便日後比對。
