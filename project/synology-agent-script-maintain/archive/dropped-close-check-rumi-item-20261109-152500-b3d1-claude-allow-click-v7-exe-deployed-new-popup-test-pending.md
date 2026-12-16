# claude-allow-click 好的 v7 版 exe 已部署到 10206-DT-016 桌面，新彈窗實測與 v8 樣板仍待在出現新彈窗的機器上做

## 現象

2026-11-09 本 session 依使用者指示，把 agent-knowledge d9141c8 的 `utils/claude-allow-click/dist/claude-allow-click.exe`（sha256 `3ceb3fa2b81f56bda16cb98070db95a0f7819b0e31dc7f40a989896367b80672`，內含 v1～v7 樣板，所有 PNG 檔頭 89504e47 已驗證）覆蓋到 `C:\Users\Synology\Desktop\claude-tools\claude-allow-click.exe`，並用 `taskkill` 關掉執行中的舊版後重新啟動（2 個 process 在跑）。這台機器目前沒有出現新彈窗，所以「新彈窗能不能被點到」沒有實測；使用者原本指定的目標路徑 `C:\Users\User\Desktop\claude-tools` 在本機不存在。

```reverify
manual: 需要在出現新版 Claude Desktop 彈窗的機器上人工確認；本機無法重現彈窗
```

## 為什麼 agent 不能直接處理

比對是靠螢幕截圖（pyautogui locateCenterOnScreen），要有實際出現的新彈窗才能判斷；沒有彈窗的機器上只能確認 exe 的雜湊與樣板檔頭，無法證明比對成功。若比對失敗，需要在那台機器截圖裁出新的 v8 按鈕圖，並由有 pyinstaller 的機器用 wrapper v1.7.1 重新打包上傳。

## 建議下一步

1. 在 `C:\Users\User` 那台（或任何會出現新彈窗的機器）把上述 sha256 的 exe 放到桌面 `claude-tools`，關掉舊版後啟動，觀察新彈窗是否被自動點下。
2. 點不到：截圖裁出新 v8 按鈕圖（PNG 檔頭須為 89504e47），交給有 pyinstaller 的機器跑 `build.ps1` 重新打包，並用 `synology-agent-script` v1.7.1 以上上傳。
3. 點得到：把 [[close-check-rumi-item-20261109-113030-f458-claude-allow-click-binaries-corrupted-on-upstream]] 與 [[close-check-rumi-item-20261109-122300-a91c-git-sync-upload-ahead-text-normalizes-binary-blobs]] 一併封存（兩筆的 wiki-ingest 待辦照原計畫做）。

## 2026-12-01 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：claude-allow-click 的權限彈窗自動點擊，要在會出現新彈窗的機器上實測，必要時重做 v8 樣板
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 2026-12-16 前提已不成立（dropped）

原因：(1) `claude-allow-click` 不在本專案範疇（`STATE.md` 範疇段只列 synology-agent-script、synology-git-backend 邊界、安裝設定與退役資產）。(2) 「用 v7 exe 測新彈窗」的前提已不存在：agent-knowledge 的 `claude-allow-click` 已到 v1.18.0，assets 含 allow_once_v9／v10、always_allow_v8、allow_for_session_v1，exe 已多次重建（fresh agent 核對）。
