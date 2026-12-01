# claude-allow-click 上游的 PNG 樣板與 exe 被文字轉碼損壞（v1.11.0 的 v7/v8 圖、dist exe、舊 v5 圖）

## 現象

2026-11-09 /close-check-rumi 步驟 6 核對 claude-allow-click v1.11.0 時發現：

- agent-knowledge 上游 commit `7e706a8`（2026-11-09 11:10，`sync: upload 7 file(s)`）中的 `utils/claude-allow-click/assets/allow_once_v7.png`、`allow_once_v8.png`、`always_allow_v7.png` 開頭 8 bytes 是 `ef bf bd 50 4e 47 0a 1a`，正確的 PNG 簽章應為 `89 50 4e 47 0d 0a 1a 0a`。0x89 被換成 UTF-8 替代字元，CRLF 被轉成 LF，因此不是有效的 PNG。
- 同一個 commit 的 `dist/claude-allow-click.exe` 從 74,142,593 bytes 膨脹到 135,159,441 bytes，開頭是 `4d 5a ef bf`，損壞方式相同，無法執行。
- `assets/allow_once_v5.png` 從更早的 `457471c` 起就是同樣的損壞狀態。
- 文字檔（`main.py`、`build.ps1`、`CHANGELOG.md`）內容正確，v1.11.0 的程式碼與 CHANGELOG 已在上游。
- 正確的副本：本機 `C:\Users\Synology\Desktop\claude-tools\claude-allow-click.exe`（75,146,197 bytes，2026-11-09 10:54 打包，可執行），以及 agent-space-rumi `archived/claude-allow-click-v7-20261109-archived-20261109.tar.gz`（commit `cfca3b1`，內含 v7 兩張樣板、main.py、build.ps1）。
- 使用者要求部署到 `C:\Users\User\Desktop\claude-tools`，但本機沒有 `C:\Users\User`，已改放到 `C:\Users\Synology\Desktop\claude-tools`。
- wiki 頁 `00-SNQ-wiki/wiki/entity/claude-allow-click.md` 還沒反映 v1.11.0，也沒記載這次的二進位損壞。

```reverify
check: git -C C:/Users/Synology/.claude/agent-knowledge log -1 --format=%H origin/master -- utils/claude-allow-click/dist/claude-allow-click.exe
still-true-if: contains 7e706a87ac4a0a8208ef97c3d812e5f43ed04062
manual: exe 與 v5／v8 圖是否修復需以 od 檢查開頭 bytes（89 50 4e 47 / 4d 5a 90 00）
```

## 為什麼 agent 不能直接處理

上傳這些檔案的路徑（synology-git-backend 的 sync upload）會把二進位檔當文字處理。如果 agent 再用同一條路徑重傳，只會再壞一次，必須先查出是哪個 action 在轉碼，並修好工具，這屬於 synology-agent-script-maintain／synology-git-backend 的治理範圍。另外，v8 圖是並行 session 加進來的，它的正確原始檔不在本 session 手上。目標部署路徑 `C:\Users\User` 屬於另一台機器或另一個帳號，要由使用者在那台機器上放置。

## 建議下一步

1. 查出 `7e706a8` 與 `457471c` 是哪個 backend action 上傳的（`sync-upload-ahead`／`write` 系列），確認它對二進位檔是否走 base64 或 binary-safe 路徑；修好後在 synology-agent-script-maintain 開 item 並加回歸測試（PNG／exe round-trip 比對 sha256）。
2. 工具修好後，把正確的 `always_allow_v7.png`／`allow_once_v7.png` 從 tarball 解出、`allow_once_v8.png` 向並行 session 的來源取回（或重新擷取），`allow_once_v5.png` 從 v1.6.0 之前的機器重新擷取或從舊 exe 的 `_MEIPASS` 抽出，exe 用桌面那份或重新跑 `build.ps1`，以 binary-safe 方式發布，然後用 `git cat-file -p origin/master:<path> | od -An -tx1 | head -1` 驗證簽章。
3. 在使用者 `C:\Users\User` 的機器上，把修好的 exe 放到 `Desktop\claude-tools`。
4. 用 /wiki-ingest 更新 `claude-allow-click` 的 wiki 頁：補上 v1.11.0 的樣板，以及「二進位檔被文字上傳弄壞」這個踩雷。

## 進度

- 2026-11-09 建議 1 完成：根因是 `synology-agent-script` v1.7.0 的 `git-sync-upload-ahead`（不是 backend 本身）會把 blob 轉成 UTF-8 文字。已修成 v1.7.1（agent-space-rumi `ef10066`），並加入 PNG／exe round-trip 回歸測試；見已封存的 synology-agent-script-maintain item `todo-git-sync-upload-ahead-binary-safe-and-build-png-preflight-20261109`。
- 2026-11-09 建議 2 部分完成：agent-knowledge `d9141c8`（claude-allow-click v1.12.0）由 v1.7.1 發布。
  - 從完好副本還原 v7 兩張樣板，檔頭為 `89504e47`。
  - exe 換成完好版，sha256 為 `3ceb3fa2…`，上游與 NAS 逐位元組一致。
  - 損毀的 v8 兩張已移除，沒有完好來源。`allow_once_v5` 已不在樣板清單。
  - `build.ps1` 新增 PNG 檔頭預檢。
- 尚未完成：
  - 建議 3：在 `C:\Users\User` 那台 pull 並部署 exe，先用 v7 測試；比對不到時，由那台重新截圖做 v8，經 wrapper v1.7.1 上傳。
  - 建議 4：/wiki-ingest。本輪的 inbox 筆記已存入，agent-workspace `bf6285a`。
  - 以上做完後，與 a91c 一起封存。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：wrapper 已修，剩 claude-allow-click 權限彈窗工具在目標機部署測試、重截 v8、wiki-ingest
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）
