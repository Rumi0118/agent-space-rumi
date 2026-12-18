# game-scheduler-project-init（舊 plan 轉入）

- 來源：舊備份 repo 的 `plans/game-scheduler-project-init`，2026-12-19 轉入；狀態判定：plan 內沒有 status 記錄，完成與否待判定。
- 個資已換成佔位符。

---

# game-scheduler-project-init

## Contract
objective: 建立 Game scheduler 長期專案頁，並在建立前完成一次「文件 vs 源碼」一致性校對
inherits: project/longterm/sikulix-game-automation.md（遊戲腳本層）、llm-wiki/wiki/game-automation-system.md
targets:
  - plans/game-scheduler-project-init/**
  - project/longterm/game-scheduler/**
outcomes:
  - id: O1
    kind: audit
    statement: game-scheduler 排程層的行為敘述，在所有現存文件中與實際源碼一致；不一致處全數列出
    scope: 5 份文件 —— (1) llm-wiki/wiki/game-automation-system.md (2) skills/game-scheduler-index/SKILL.md (3) skills/game-sikulix-index/SKILL.md (4) D:\...\game-scheduler\SKILL.md（源碼，真相基準）(5) D:\...\game-scheduler\CHANGELOG.md
    verification: 每份文件就 6 項排程層斷言（tick 間隔／Nikke-GF2-Bahamut 觸發條件／Ankulua 觸發條件／hour>=21 行為／pending queue timeout／RebootV4 現況）與源碼逐項比對，findings 全數記錄且每筆有 disposition
  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: project/longterm/game-scheduler/ 專案資料夾存在（六檔骨架：INDEX / requirements-raw / agent{AGENT,PROJECT} / runtime{RESUME,PROCESS_LOG}）且內容以源碼為準；O1 中 disposition=fix 的 finding 已落地，disposition=defer 的 finding 全數寫入該頁待辦區
    verification: 六個檔案皆存在 + runtime/RESUME.md 的下一步逐條對得上 O1 findings + F8 目標檔案已不存在
completion: all outcomes GREEN

## Evidence
- outcome: O1
  checked: 5 / 5
  enumeration: |
    D1 llm-wiki/wiki/game-automation-system.md          — 6 項斷言全對（tick 5min、queue 設計表、21 點 EveningResetDate、no timeout、RebootV4 退役、push-log 10min）
    D2 skills/game-scheduler-index/SKILL.md             — 3 項錯（tick、觸發表 sem 條件、第二輪 600min）
    D3 skills/game-sikulix-index/SKILL.md               — 3 項錯（tick、RebootV4 Active、push-log 2min + DropboxRealSync）
    D4 D:\...\game-scheduler\SKILL.md（真相基準）       — 逐行核對：$IntervalMin=5 (L60)、Invoke-Tick (L282-345)、Invoke-Bat queue (L198-226)、pendingTimer 無 timeout (L510-516)、Test-SemFree (L90)
    D5 D:\...\game-scheduler\CHANGELOG.md               — 缺 2026-08-26 條目；模板逃逸；v1.3.6 以下編碼損毀
  findings:
    - id: F1
      location: skills/game-scheduler-index/SKILL.md（架構表）
      issue: tick 寫「每 15 分鐘」，源碼 $IntervalMin = 5
      disposition: defer   # → 專案頁待辦 D1
    - id: F2
      location: skills/game-scheduler-index/SKILL.md（觸發規則表）
      issue: Nikke/GF2/Bahamut 寫「finish sem 不存在 + sem 空閒」，源碼已移除 Test-SemFree 前置判斷改為 queue
      disposition: defer   # → D1
    - id: F3
      location: skills/game-scheduler-index/SKILL.md（觸發規則表 第二輪欄）
      issue: 寫「hour>=21 + finish sem 存在 + log > 600 min 未更新」，源碼無 600 分鐘判斷，實為刪除 finish sem 使下輪自然重觸發
      disposition: defer   # → D1
    - id: F4
      location: skills/game-sikulix-index/SKILL.md（System Architecture 表）
      issue: tick 寫 15 分鐘；RebootV4.py 標 Active (resident) watchdog，實際 2026-08-08 已完全退役
      disposition: defer   # → D2
    - id: F5
      location: skills/game-sikulix-index/SKILL.md（Current flow）+ skills/game-log-bridge description
      issue: 仍寫 push-log 每 2 分鐘、鏡像到 DropboxRealSync；實為 10 分鐘，DropboxRealSync 已於 2026-08-21 刪除
      disposition: defer   # → D3
    - id: F6
      location: D:\...\game-scheduler\CHANGELOG.md
      issue: 2026-08-26 queue fix 未記錄；頂部條目有 ${'$'}pendingTimer 模板逃逸；v1.3.6 以下中文亂碼
      disposition: defer   # → D4
    - id: F7
      location: SKL\PokeCard.bat
      issue: exit /b 前的 pause 曾宣稱完成但查無 commit，仍未落地
      disposition: defer   # → D5
    - id: F8
      location: <DROPBOX-ROOT>\Game\game-scheduler\game-sync.log
      issue: 2.43 GB 孤兒 robocopy log，最後寫入 2026-08-15；現行源碼寫的是 {LogPath}\game-sync_{date}.log（SKILL.md:117），無任何程式碼引用此檔
      disposition: fix
- outcome: O2
  evidence: |
    - project/longterm/game-scheduler/agent/PROJECT.md 已建立，內容 §2 全部標註源碼行號，經逐行核對（結構調整後的完整清單見下方「Evidence 補充」）
    - F1–F7（disposition=defer）逐條寫入該頁 §6 待辦：F1-F3→D1、F4→D2、F5→D3、F6→D4、F7→D5
    - F8（disposition=fix）已執行：Remove-Item 後 Test-Path 回傳 DELETED；D: 剩餘空間 32,401,788,928 bytes
    - 未執行任何 deploy.ps1，排程器源碼與運行中的 process 未被觸碰

## Contract 修訂紀錄
- 2026-08-28：使用者於執行後追加結構規格（專案為資料夾，非單一 md）。
  依 CONTRACT.md §7，targets 由 `project/longterm/game-scheduler.md` 改為 `project/longterm/game-scheduler/**`，
  O2 的 statement / verification 同步調整。此修訂發生在任何 commit 之前，git 歷史中首次出現的 Contract 即為修訂後版本，故 I-1-5（Evidence commit 後修改 Contract）不成立，無須 `contract-amend:` 前綴。
  outcome 未移除、scope 未縮小、verification 未放寬。

## Evidence 補充（結構調整後）
- outcome: O2
  evidence: |
    project/longterm/game-scheduler/
      INDEX.md               導覽索引 + 真相優先序
      requirements-raw.md    使用者原話 verbatim（兩則）+ 附圖骨架轉寫
      agent/AGENT.md         新 session 進入點（開場檢查 / 硬事實 / 紅線 / 常用指令 / 關聯資產）
      agent/PROJECT.md       排程層規格，§2 每條行為標源碼行號（原 game-scheduler.md 移入）
      runtime/RESUME.md      進度 + 下一步 D1–D5 + 待使用者決定 Q1/Q2
      runtime/PROCESS_LOG.md 2026-08-28 session 紀錄（含 8 筆 finding 表）
    - F1–F7（defer）逐條落在 runtime/RESUME.md 的「下一步」與 agent/PROJECT.md §6 指標
    - 骨架依使用者提供的圖重建；vpn-plus-server-upgrade-test 原骨架不在本機（<CLAUDECODE-ROOT>、D:\、R:\ 皆 find 無果），已於 requirements-raw.md 註記