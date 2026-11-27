# git-sync-upload-ahead 在 origin 落後上游時應先自動 fetch；permission-lifecycle analyze 耗時超過 180 秒

**現象**：2026-11-27 /close-check-rumi 步驟 3 兩次遇到固定動作需人工補一步：
1. `git-sync-upload-ahead`（agent-workspace）在本機 clone 的 `origin/master` 落後真實上游時，直接回報 diverged 且 rebase 衝突中止；實際上先 `git fetch origin` 再重試即成功。這是不需 LLM 判斷的固定前置動作。另外未帶 `-Branch` 會丟 `-Branch required`，也可預設為目前分支。
2. `permission-lifecycle-clean.ps1 -Action analyze` 在 369 筆 exec-log 視窗上跑超過 180 秒，被轉到背景，收尾流程得額外等待與讀檔。

```reverify
manual: 需對 git-sync-upload-ahead 與 analyze 實測，無法機械重驗
```

**為什麼 agent 不能直接處理**：兩者都是 governed script（synology-agent-script、permission-lifecycle）的行為變更，須走 asset-set 與版本發布；本輪收尾使用者不在線，且改 wrapper 動作屬本專案的維護範圍而非 close-check-rumi。

**建議下一步**：
1. `git-sync-upload-ahead` 在判定 diverged 前先 `git fetch origin`，並在未帶 `-Branch` 時預設目前分支；補 tests/self。
2. 找出 `analyze` 的耗時段落（逐筆 regex 或重複讀 accepted-prompts.json），改為單次載入，目標 60 秒內。
