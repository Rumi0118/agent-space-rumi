# synology-agent-script 的 archive-move 因 archiveShareRoot 未設定而無法使用

## 現象
2026-10-21 close-check-rumi 步驟 1 要把本輪暫存目錄（`C:\AI_cowork\scratch_r17\p6`、`p10`）以 `archive-move` 封存時失敗：設定檔 `archiveShareRoot` 為空，且未帶 `-DestShare`。最後改以規定的備援路徑 `C:\ClaudeCode\tmp\.trash\20261021\scratch_r17\` 處理。`archive-move` 是步驟 1「刪除有疑慮時」的指定機制，此狀態使該機制在本機實際不可用。

## 為什麼 agent 不能直接處理
`archiveShareRoot` 指向一個 NAS 網路分享的路徑，值由使用者決定（哪個分享、哪個資料夾、權限），agent 無法推得；自行猜一個路徑寫入設定會讓資料被送到錯誤位置。

## 建議下一步
- 使用者在 `synology-agent-script` 的 config 設定 `archiveShareRoot`（參考 `skills/synology-agent-script/SKILL.md` 與 `tests/self/archive-move-dest-config.ps1`），之後用小目錄實測一次 archive-move（雜湊核對通過才清空本機）。
- 同時考慮：未設定時腳本是否應在 `-Action describe` 或 verify 階段提早提示。

```reverify
manual: archiveShareRoot lives in a local Windows config, not readable by the NAS-side scanner
```
