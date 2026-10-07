---
source: STATE.md
source_heading: "待辦 (sub-item: lines 229-302)"
original_date: n/a
status: todo
---

- [ ] **把 todo 業務邏輯搬進 `synology-git-tools`，`todo-sync` 只留 UI**（2026-08-30 使用者裁示方向）

  使用者原話：「todo-sync 這個應該都在 synology-git-tools 裡面，todo-sync 應該只剩下使用者 UI 介面」。

  **現況與此相反**（2026-08-30 讀 code 確認）：

  ```
  synology-git-tools.ps1  Do-TodoList/Add/Edit/Done/Delete
    -> Invoke-TodoSync（:199-212）
       -> powershell.exe -NoProfile -File todo-sync.ps1     <- 邏輯全在這一側
          todo-sync.ps1 有自己的 Invoke-Backend（:84）
          自己的 config（含 :44 的 synologyGitBackendPath 預設值）
          自己呼叫 backend read / write / list
  ```

  `synology-git-tools` 的 todo 部分**沒有任何自己的實作**，五個 action 全是轉呼叫，它連 backend
  都不碰。而 `todo-sync.ps1` **也不是 UI**：`param` 的 ValidateSet 是
  `init/show-config/list/add/edit/done/delete/show-plan/gui/gui-rows`，十個 action 裡只有
  `gui` / `gui-rows` 沾到 UI，目錄下也沒有任何 GUI 檔案。也就是**業務邏輯放在 desktop-tool 裡，
  agent 工具反過來去呼叫它**。

  **三個已知缺陷都源自這個分層錯誤，搬完會一起消失**：

  1. `todo-sync.ps1:119,135` 傳 `LocalPath`，backend 的參數名是 `-LocalFile` → `add/edit/done/delete`
     全部失敗，`list/show-plan` 正常（讀取不經過該參數），所以工具表面上像是好的。
     `todo-sync/KNOWLEDGE.md:27` 還把錯的參數名寫成事實。新實作直接用對的參數名即可，不必修。
  2. 兩份 backend 路徑設定（`%APPDATA%\synology-git-tools\config.json` 與
     `%APPDATA%\todo-sync\config.json`），2026-08-30 各修過一次死路徑。搬完只剩一份。
  3. `Invoke-TodoSync:204-210` 組 `$psArgs` 時 `$k; $_.Value` 未加引號 → 帶空白的 `-Title`
     被拆成多個位置參數而 bind 失敗。這是**跨 process 邊界**才有的問題，同一支 script 內不會發生。

  **搬移範圍**：`list` / `add` / `edit` / `done` / `delete` / `show-plan` 六個 action 的實作
  移入 `synology-git-tools`；`todo-sync` 只留 `gui` / `gui-rows`（以及 `init` / `show-config`
  若 UI 仍需要）。跨兩個 governed asset，走 `/asset-set` + `/execute-division`。

  **2026-09-01 補充：實際比對 script-steward.ps1（`todo-management` SKILL 現行實際呼叫的 backend）
  vs synology-git-tools.ps1 現有 `todo-*` 六個 action，落差比上面「業務邏輯還沒搬」記載的更具體**：

  | script-steward（現行，`todo-management` 實際呼叫） | synology-git-tools（現有） | 落差 |
  |---|---|---|
  | `todo-add -Category -Summary [-BodyFile]` | `todo-add -Title -Category [-Body/-BodyFile]` | 可對應，但 param 命名不同（`Summary` vs `Title`） |
  | `todo-complete -Match`（關鍵字比對，0 筆／2+ 筆都報錯要求換更明確關鍵字） | `todo-done -Id` | **模型不相容**：TODO.md 本身無 Id 欄位，`-Id` 語意無法直接套用 |
  | `todo-list-categories`（列出所有 `## [XXX]` heading） | 無 | **缺** |
  | `todo-append-body -Match -BodyFile`（相似合併用，`todo-management/SKILL.md` Add Process 3.5 依賴） | 無 | **缺** |
  | `todo-move-category -Match -ToCategory`（Reorganize Process 依賴） | 無 | **缺** |
  | `todo-list-open`（依 heading 分組列出，含未完成總數） | `todo-list [-JsonOut]`，委派已知會壞的 `todo-sync.ps1` | 委派鏈斷裂，輸出格式未驗證 |
  | 無 | `todo-edit -Id -Title` | synology-git-tools 多出，但同樣卡在 Id 模型 |
  | 無（`todo-complete` 兼刪除語意） | `todo-delete -Id [-Force]` | synology-git-tools 多一個獨立刪除動作，語意上比較貼近 SKILL.md 的 Delete Process，但一樣卡 Id |
  | 無 | `todo-show-plan -Id [-JsonOut]` | synology-git-tools 多出，`todo-management` 目前無對應需求 |

  **根本落差**（比逐項缺口更關鍵）：synology-git-tools 的 `todo-*` 全部假設「條目有 opaque Id 可查」，
  但 TODO.md 實際格式（`- [ ] **[Category] Summary**`，見 `todo-management/SKILL.md` §TODO.md Format）
  **沒有 Id 欄位**，是靠 `-Match` 關鍵字子字串比對定位條目。要讓 synology-git-tools 真正接手 todo 業務，
  **不是只補上面 3 個缺的 action**，是要先決定：（a）synology-git-tools 的 todo-* 改成關鍵字比對模型
  （放棄 Id-based 介面），或（b）幫 TODO.md 格式加 Id 欄位（連帶影響 `todo-management` SKILL 的
  Format 規格與既有 TODO.md 全部條目的遷移成本）。這個模型決策沒做之前，搬遷本身無法真的開始，
  純粹補 action 名稱只會做出一批介面對不上實際資料格式的空殼。

  **順帶記一筆事實**：`script-steward.ps1` 對應的 CLI 資產**遠端已於 2026-08-26 封存**
  （`08-archive/skill/script-steward-cli-archived-20260826.tar.gz`），本機
  `C:\ClaudeCode\work-script\script-steward\` 是唯一還在跑的活體，`todo-management` SKILL
  是它最後一個實際消費者——語意上「棄用」已定案，只差搬遷動作本身還沒完成。
  （相關草稿見 `02-project/one-shot/20260901-todo-management-synology-git-tools-rewrite/`，
  該草稿描述 `todo-management` 換 backend 後的目標契約，尚未落地，等本項目的模型決策定案。）

  **與現有條目的三處交互，需一併裁示**：

  - 上方「修正 todo-sync 路徑（設定指向 `C:\ClaudeCode\todo-sync\todo-sync.ps1`，不存在）」
    **已於 2026-08-30 由 config 修復解決**（詳見下方 runtime config 那條），可勾銷。
  - 上方「todo-sync 改 skill class：`06-utils/desktop-tools/todo-sync/` → `03-skills/tools/todo-sync/`」
    **與本條方向衝突**：那條是把整包當 skill 搬走，本條是把邏輯抽出、只留 UI 在 desktop-tools。
    兩者不能都做，要選一個。
  - 上方「保留（不動）」清單把 `06-utils/desktop-tools/todo-sync/` 描述為「GUI，供人用」，
    **與實際不符**——它目前是 CLI，十個 action 只有兩個是 GUI。該描述在搬移完成後才會成立。
