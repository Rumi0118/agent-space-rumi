---
kind: draft
status: 尚未經 QA subagent 審核，尚未寫入 07-plans/ 正式生效
created: 2026-09-02
---

# Contract 草稿：synology-agent-workspace-boundary-split

本檔案是 `02-project/repeatable/asset-maintain/synology-agent-workspace-maintain/STATE.md`（本案例 2026-09-04
已改名，原名 `synology-git-tools-maintain`，見該檔「案例改名」節）「執行進度（2026-09-02，本 session）」
一節提到的 Contract 草稿完整逐字版。**本草稿已被 `07-plans/synology-agent-workspace-split-and-path-space-fix/`
的正式 Contract 取代並執行完成（todo-* 範圍決策不同：本草稿選擇搬遷、正式執行版選擇不搬遷/延後）**，保留於此
僅供歷史對照，不再是待執行項目。

**下一步固定流程（使用者已裁示，不需再問）**：
1. 建立 QA subagent，執行 `/qa-execution-mode`，不信任任何未經驗證說法，審核本草稿。subagent 要能自己用 synology-git-tools 的 git-read/git-list 去查證 CONTRACT.md、STATE.md 等內容，不能只信任草稿文字。
2. 我依 QA 回饋修正草稿 → 再送審 → 反覆，**上限 5 回合**（從審核開始那一輪算起）。超過 5 回合未核准就停下來問使用者，不要自己降標準過關。
3. 核准後才把 Contract 區塊正式寫入 `07-plans/synology-agent-workspace-boundary-split/synology-agent-workspace-boundary-split.md` 並 commit（`contract:` 前綴，須早於任何觸及 targets 的實作 commit——CONTRACT.md I-1 規則 1）。
4. 實作階段另建第二個 QA subagent（同樣先執行 `/qa-execution-mode`），監督：修改目標必須在審核通過的範圍內、關聯使用到的 SKILL 檢查範圍也要覆蓋、不允許用理由跳過、不允許縮小涵蓋範圍、不允許檢查項目內容不確實。
5. 每完成一段實作後，交給該 subagent 審核執行過程；不合格是**整段重做**，不是修改。

---

## Contract

```yaml
objective: 依 02-project/cases/synology-git-tools-maintain/STATE.md 2026-09-02 已裁決之邊界重拉方向，建立 synology-agent-workspace 取代 synology-git-tools（本地端 agent CLI，吸收 todo-*/skills-*/memory-*、拿掉 git-* passthrough），並完成新舊資產交接、repo-clone 文件更新、已知機器 Junction 遷移。

targets:
  - 03-skills/tools/synology-agent-workspace/**
  - 03-skills/tools/synology-git-tools/**
  - 06-utils/claude-tools/**
  - 01-intro/2. repo-clone/**
  - 02-project/cases/synology-git-tools-maintain/**
  - 08-archive/skill/**

outcomes:
  - id: O1
    kind: audit
    statement: 窮舉現有 synology-git-tools 生態系內所有消費者與自我引用點（SKILL 自身/config/其餘 SKILL 依賴/機器 Junction 記錄），作為新資產覆蓋範圍與退役範圍的依據
    scope: |
      (a) 03-skills/tools/synology-git-tools/ 全部檔案（SKILL.md/script/*.ps1/config 範本）
      (b) 06-utils/claude-tools/ 下 script-steward/skills-manager/todo-sync 三個舊 CLI 目錄全部檔案
      (c) 全 repo 對字串 "synology-git-tools" 的引用（grep 全庫，含 01-intro/、03-skills/behaviors/、02-project/）
      (d) todo-management SKILL 對 script-steward 的呼叫點
      (e) 本機 %APPDATA%\synology-git-tools\config.json、%APPDATA%\todo-sync\config.json 兩份 runtime config
      (f) 本機已知 Junction 安裝記錄（至少本機一台，來源：STATE.md 既有記載；其他機器目前無法從本 session 直接枚舉，若無法窮舉需在 finding 中明示 method: sample 並說明原因，不得假裝已窮盡）
    verification: 對 (a)-(f) 六類逐項列出清單與檢查結果，findings 記錄每個消費點目前的呼叫方式與是否會被本次變動影響；清單需可重現（附 grep 指令或檔案枚舉方式）

  - id: O2
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: synology-agent-workspace 建立完成，todo-*（六個 action，採關鍵字比對模型，與 todo-management SKILL 既有 TODO.md 格式相容，不新增 Id 欄位）/skills-*（index/Junction 管理，skills-delete 改呼叫 synology-git-backend 的 write+publish/push-files，移除自刻 raw ssh）/memory-* 三組 action 全數實作並可運作，git-* 六個 passthrough action 移除
    verification: describe action 回傳的 actions 清單不含 git-*；todo-*/skills-*/memory-* 逐一實測（比照既有 execute-item PASS 記錄方式，含至少一次 add/complete/list 實際操作驗證輸出正確）

  - id: O3
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: 01-intro/2. repo-clone 安裝文件更新為 synology-agent-workspace 安裝步驟；本機既有 synology-git-tools Junction 移除並重建為 synology-agent-workspace
    verification: 文件內容不再指示安裝 synology-git-tools；本機 Junction 實際切換後以新資產跑一次 describe 驗證可用

  - id: O4
    kind: fix
    audit_ref: O1
    covers: all-fix-disposition
    statement: synology-git-tools 封存（依既有 08-archive/skill/<name>-cli-archived-YYYYMMDD.tar.gz 慣例），06-utils/claude-tools/ 下 script-steward/skills-manager/todo-sync 三個舊 CLI 依 STATE.md 既定封存步驟退役，06-utils/claude-tools/ 根層 README.md/SKILL.md 移除退役條目
    verification: 四個目錄（synology-git-tools + 三舊 CLI）在 remote repo 中已不存在於原路徑，08-archive/skill/ 下可找到對應 tar.gz；06-utils/claude-tools/README.md 內容核對不含已退役條目

completion: all outcomes GREEN
```

## 額外背景決策（QA 審核時要一併核對是否合理、有無矛盾）

1. **todo-* 資料模型爭議**：舊 synology-git-tools 假設條目有 opaque Id，但 TODO.md 實際格式無 Id 欄位，靠 `-Match` 關鍵字比對定位。O2 選擇「採用關鍵字比對模型，不改 TODO.md 格式」而非「幫 TODO.md 加 Id 欄位」，理由是避免既有條目遷移成本、且與 todo-management SKILL 現行實際呼叫方式一致。**這是本草稿唯一自行做的模型決策，QA 應重點核對是否有遺漏的關聯 SKILL 或既有機制沒被涵蓋到**（例如 todo-management SKILL.md 的 Format 規格、既有 execute-division 對 TODO.md 的依賴）。
2. **本次不建立專案層 CONTRACT.md**：這次架構重整只做一次，依 CONTRACT.md「若某專案實際上只會執行一次，不需要專案層 CONTRACT.md」的規則，直接寫 `07-plans/` 執行層 Contract。
3. **STATE.md 最新一筆待辦（2026-09-02，另一 session 新增，本草稿撰寫時已知）**：`%APPDATA%\synology-git-tools\config.json` 的 `todoPath` 寫死 `07-plans/TODO.md`（TODO.md 主檔已搬過），與「todo-* 相關 action 不應寫死路徑，應動態解析」的既有規格衝突——這條與 O2 的搬遷範圍相關，QA 審核時應確認 O2 verification 有沒有涵蓋到「新資產的 todo-* 不得沿用這份寫死的 config.json todoPath」。
