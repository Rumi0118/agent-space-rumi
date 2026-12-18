# game-automation-ops SKILL 建立計畫

## 目標

建立 `game-automation-ops` SKILL（asset-set functional kind），整合各遊戲 bat 修復方法、排程未啟動診斷 SOP、finish semaphore 機制，做為遊戲自動化系統的運維參考。

## 背景與原料

### Bat 各遊戲差異（2026-08-04 事故後修復完成）

| bat | cd /d | 完整路徑 | Done echo | 特殊 |
|---|---|---|---|---|
| Nikke.bat | ✓ | ✓ | ✓ D:\GF2.txt | exit /b |
| GF2.bat | ✓ | ✓ | ✓ D:\GF2.txt | exit /b |
| Bahamut.bat | ✓ | ✓ | ✗ | exit /b |
| Ankulua.bat | ✓ | ✓ | ✗ | exit /b |
| PokeCard.bat | ✓ | ✓ | ✗ | exit /b |
| RebootV4.bat | ✓ | ✓ | ✗ | call + pause |

### 遊戲特有 KNOWLEDGE（來自既有 SKILL）

**Nikke**：
- `runcmd-cmd-window-dependency`：RunCMD 依賴預先開啟的 CMD 視窗，重啟後不自動恢復
- `undefined-function-infinitepassgetcheck`：InfinitePass() 呼叫未定義函式，watchdog 會自動重啟
- `exitapp-rightclick-no-timeout-fixed`：ExitAPP 右鍵迴圈已於 2026-08-14 加上 tmp>10 守衛

**GF2**：
- `manual-task-toggle-block-not-a-diff-error`：檔案底部任務切換區塊是使用者手動註解切換，git diff 顯示變動是正常的
- `unexplained-short-run-not-necessarily-a-bug`：無 Exception 的短暫跑完不一定是 bug，等下一輪確認

**共用**：
- D:\GF2.txt：1 秒內出現 Done = SikuliX 未啟動（僅 Nikke/GF2 bat 有此行）
- Finish semaphore：`Detail\<Project>_<Project>_<date>_Log.txt`（Project 重複兩次）
- Semaphore deadlock：2026-08-08 修復，scheduler 端移除先寫鎖，改由 process tracking 管理

### 分工邊界

| SKILL | 範圍 |
|---|---|
| game-automation-ops（本計畫） | 診斷、修復、機制說明 |
| game-sikulix-skl-deploy | 打包 .skl、git deploy |
| game-sikulix-run-validate | 驗證腳本執行結果（查 log） |
| game-scheduler | game-scheduler.ps1 設定與排程管理 |

## 執行分支

### Branch 1: create-skill-files

建立 game-automation-ops SKILL 的 4 個 asset-set 檔案：
- README.md（goal-form bullets）
- SKILL.md（英文，含 bat 修復 checklist、診斷 SOP、finish semaphore 機制、KNOWLEDGE INDEX）
- KNOWLEDGE.md（各遊戲特有知識條目）
- USER-PROMPT.md（使用者原始文字）

目標路徑：`~/.claude/skills/game-automation-ops/`
