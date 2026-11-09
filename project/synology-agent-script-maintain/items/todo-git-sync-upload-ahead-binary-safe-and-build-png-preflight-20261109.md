# git-sync-upload-ahead 要能二進位安全上傳，並在 claude-allow-click 的 build.ps1 加 PNG 檔頭預檢

- 建立：2026-11-09（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化／wrapper 缺口
- Priority：高（已造成上游二進位檔損毀）

## 現象

`synology-agent-script.ps1` 的 `Do-GitSyncUploadAhead`（第 1177 行附近）讀入 blob 位元組後以 `UTF8Encoding.GetString` 解碼、正規化換行、補結尾換行再寫出，對 PNG／exe 等二進位檔會改寫內容（0x89 變 EF BF BD、exe 74 MB 變 135 MB）。來源與影響範圍見 [[close-check-rumi-item-20261109-122300-a91c-git-sync-upload-ahead-text-normalizes-binary-blobs]]。另外 `utils/claude-allow-click/build.ps1` 打包前沒有檢查 `assets/*.png` 檔頭，壞圖會被 `main.py` 靜默略過、exe 照樣建出來，使用者只看到「沒有自動點 allow」。

```reverify
check: grep -n GetString C:/Users/User/.claude/agent-space-rumi/skill/synology-agent-script/script/synology-agent-script.ps1
still-true-if: contains GetString
manual: 另需確認 build.ps1 已有 89504e47 檔頭預檢
```

## 為什麼 agent 不能直接處理

這是機械動作，不需 LLM 判斷，但修改 wrapper 屬於 synology-agent-script 的行為變更，要有回歸測試與驗收；收尾流程只記錄動作存在，是否動手由專案流程另行處理。

## 建議下一步

1. 在 `git-sync-upload-ahead` 對每個檔案先判斷是否為二進位（含 NUL 或非有效 UTF-8），二進位檔一律以位元組原樣 scp／寫入，不做解碼、換行轉換與補結尾換行；文字檔行為維持不變。
2. 加回歸測試：把 PNG 與 exe 各一份走完整上傳流程，來回後 sha256 必須相同；文字檔 CRLF 行為另有案例。
3. `utils/claude-allow-click/build.ps1` 在 pyinstaller 之前逐一檢查 `assets/*.png` 前四位元組為 `89504e47`，不符就中止並列出檔名。
