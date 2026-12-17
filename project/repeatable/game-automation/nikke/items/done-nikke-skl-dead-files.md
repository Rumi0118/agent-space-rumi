# F3 — `Nikke.skl` 部署方式與死檔清理

**狀態**：已結案（2026-11-09 使用者裁示並封存三檔；後續處理見該 item 追記）
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F3 逐字保留）

`SKL\Nikke.bat`：bat 跑的是 `runsikulix.cmd -r ..\Nikke.sikuli`（**資料夾模式**），`SKL\Nikke.skl` 停在 2026-08-20、`Nikke.py` 是 2026-08-28，兩者早已不同步但不影響執行。GF2 專案文件的「重打包 `.skl`」那步套到 Nikke 是多餘動作。

**disposition**：open（使用者未回覆；`Nikke.skl` / `Nikke.skl.bak` / 0 byte 的 `Nikke.zip` 是否清掉待決）

## 待使用者決定

- Nikke 部署確定不需打包 `.skl`？`Nikke.skl` / `.bak` / 0 byte `.zip` 要不要清掉？

## 裁示結果（2026-11-09）
- 現況：`SKL\Nikke.skl`（2,477,252 B，08-20）、`Nikke.skl.bak`（2,230,488 B，07-23）、`Nikke.zip`（0 B，08-20）仍在；`Nikke.bat` 跑資料夾模式。
- 使用者回答（原話）：「依照新版 /game-fix 規則處理」。我的理解待確認前不動檔：刪除前先列清單、先做 known-good 快照、不動使用者既有檔案未經許可（見 /game-fix 硬性規則 5、6）。**尚未刪任何檔案。**

## 處理結果（2026-11-09，依新版 /game-fix 硬性規則 9）
- 前置核對：`Nikke.bat` 跑資料夾模式；在 Sikulix-new 的 .py/.bat/.cmd/.ps1 與 game-scheduler.ps1 內 grep `Nikke.skl`／`Nikke.zip` 無引用。
- 封存：`Nikke.skl`(2,477,252 B)、`Nikke.skl.bak`(2,230,488 B)、`Nikke.zip`(0 B) 複製到 `\192.168.14.14\OldData\game-fix\nikke\2026-11-09\Sikulix-new\SKL\`，三檔大小與來源一致，另寫 `MANIFEST.txt`；之後才刪本機。`SKL\` 現剩 `Nikke.bat`、`NikkeArkCap.skl`。
- 更正：先前我沒讀新版 SKILL.md，把「依新版處理」理解成「列清單＋做快照」，那是舊版推論，不是新版內容。
- 狀態：結案（封存，非刪除）。

## 追記（2026-11-09 12:55）：已封存的三檔又出現在 SKL
- `Sikulix-new\SKL\` 又有 `Nikke.skl`（2,477,252 B，mtime 2026-08-20）、`Nikke.skl.bak`（2,230,488 B，2026-07-23）、`Nikke.zip`（0 B）；中午封存後我已刪除本機（當時只剩 `Nikke.bat`、`NikkeArkCap.skl`）。mtime 是舊日期，代表是被某個同步來源還原回來，不是新產生。OldData 內已有一份（`game-fix\nikke\2026-11-09\`）。
- 不能說：是哪個同步（Dropbox 家用機無客戶端、NAS pull-scripts、game-sync）還原的；未查。
- 暫不再刪，避免與同步來源來回拉扯；之後查出是誰把它們帶回來再處理（可能要在來源端移除）。
