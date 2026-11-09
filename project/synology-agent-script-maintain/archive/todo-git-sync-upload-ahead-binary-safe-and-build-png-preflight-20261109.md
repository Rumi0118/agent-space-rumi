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

## 進度

- 2026-11-09 建議 1、2 完成：synology-agent-script v1.7.1（commit `eabc9ce`）。blob 含 NUL，或 strict UTF-8 decoder 解碼失敗時，視為二進位，以 `WriteAllBytes` 原樣寫出；文字檔仍做 CR/CRLF→LF 並補結尾 LF。
  - 回歸測試：`tests/git-sync-upload-ahead.tests.ps1 -Only binary-png-roundtrip-exact`（PNG 檔頭 + 單獨 CR + 非法 UTF-8）、`-Only binary-exe-roundtrip-exact`（MZ + NUL + CRLF，無結尾 LF）。上傳 bytes 必須與 blob 完全一致；修正前 RED 的輸出與實際損毀模式相同（`ef bf bd 50 4e 47 0a…`）。`-Only all` 21 案例 PASS（含 3 個 live SSH e2e）。
  - `tests/self/upload-ahead-binary-safe.ps1` GREEN。run-self-tests 另有 7 個 RED，在 committed HEAD 基準上本來就存在，與本修正無關：掃描規則誤判 ssh／`C:\Users` 字樣，以及 `upload-ahead-publish-chain` 的 describe 清單停在 v1.3.9。
- 2026-11-09 建議 3 完成，並重新發布：agent-knowledge `utils/claude-allow-click` v1.12.0（上游 `d9141c8`，由 wrapper v1.7.1 發布）。
  - `build.ps1` 在呼叫 pyinstaller 前檢查每張 `assets/*.png` 的前四位元組是否為 `89504e47`，不符就列出檔名並中止。
  - 從本機完好副本還原 `allow_once_v7.png`、`always_allow_v7.png`，兩張檔頭都是 `89504e47`。
  - exe 換回完好版，sha256 為 `3ceb3fa2…`。上游 blob 與 NAS 工作樹的檔案逐位元組一致。
  - 損毀的 v8 兩張已移除，沒有完好來源，需要在出現新彈窗的機器上重新截圖。
  - `.gitattributes` 補上 `*.exe binary`。
  - execute-target `target-20261109-upload-ahead-binary-safe` 的 2/2 branch 已 COMPLETE。本 item 結案。
- 注意：12:45 另一個 session 對本 clone 執行 `reset` 到 `origin/master`，未 commit 的修正因此被洗掉，這次是重新套用。之後改動要盡早 commit。
