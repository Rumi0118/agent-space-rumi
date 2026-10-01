# todo: `permission-lifecycle` 實際生效的 hook 副本完全不在 manifest 追蹤範圍內，`/space-verify` 的「6/6 OK」沒有涵蓋它

**來源**：原記錄於 `close-check-rumi` 專案 item 10（`close-check-rumi-item-10-permission-lifecycle-live-hook-untracked-by-manifest.md`），2026-10-01 搬移整併至本專案，逐字保留原文。

**狀態**：待辦（結構性缺口記錄，尚未裁示處理方向）

以下為原 item 10 逐字內容：

---

## 現象

2026-09-30（同日第六次執行）步驟 1（`/close-session-check` Intent 1）過程中，核對
`permission-lifecycle` 的部署現況時發現：這台機器上 `permission-lifecycle` 這個 hook 有**兩個互不相干、
不同步的部署位置**：

1. `C:\Users\User\.claude\skills\permission-lifecycle\`——`install-items.json` manifest 內
   `id: permission-lifecycle` 追蹤的目標（`source_subpath: skill/permission-lifecycle`，
   `deploy_target: skills/permission-lifecycle`），是 repo 內容的 junction，`/space-verify` 步驟 2
   對它做 `deploy-item.ps1 -Op check` 會回報 `OK`（junction 狀態正確即算過關）。這個位置本身另外
   還有一個獨立問題：頂層與 `hooks/` 子資料夾各自有一份 `hook-pretooluse-block.ps1`，兩者內容不同步
   （頂層仍保留 `git reset --hard`/`git clean -f`/`git push --force` 三條硬擋規則，`hooks/` 子資料夾
   版本已移除，只剩註解提及）——但這只是「repo 來源樹裡兩份檔案不同步」，不是本項要記錄的問題。
2. `C:\Users\User\.claude\hooks\permission-lifecycle\hooks\hook-pretooluse-block.ps1`——用
   `grep -rn "hook-pretooluse-block" settings.json` 確認，這才是**實際掛進 `settings.json` 的
   PreToolUse hook**、每次工具呼叫真正執行的那一份。用 PowerShell `Get-Item` 檢查其所在目錄
   `LinkType` 為空——**是一個真實、獨立的資料夾，不是 junction**，代表它從來不會隨 repo 更新自動同步。
   對 `install-items.json`（`agent-framework`、`agent-space-rumi` 兩邊的 manifest 都查過）做
   `grep -rln "hooks/permission-lifecycle"` 完全沒有任何一筆——這個路徑**沒有被任何 manifest 項目
   追蹤**，`deploy-item.ps1`／`/space-verify` 步驟 2 根本不會檢查它。

也就是說：`/space-verify` 回報「6/6 manifest 項目皆 OK」時，驗證的是 `skills/permission-lifecycle`
這個 junction 本身的連結正確性，但**完全沒有驗證 `hooks/permission-lifecycle` 這份真正在執行、且已知
與 repo 來源版本脫鉤的獨立副本**是否過期、是否與治理資產的最新政策一致。`close-check-rumi` 專案另記載過
（item 5）「本機實際部署生效的 hook 副本是過期版本」（落後 21 個 commit、仍保留已被上游移除的三條硬擋規則）
正是指這份 `hooks/permission-lifecycle` 副本——item 5 記錄的是「這次觀察到它是舊版」的具體事實，本項要記錄的是
更底層一層的**結構性缺口**：manifest 完全沒有機制去追蹤/更新這個路徑，就算這次手動修好版本落差，
下次 repo 政策再改，這裡還是會無聲地繼續用舊版，`/space-verify` 仍然只會回報「6/6 OK」。

## 為什麼 agent 不能直接處理

- 修法牽涉治理層決策，不只是「補一行設定」：可能的方向至少有兩種——(a) 把
  `install-items.json` 新增一個項目、把 `C:\Users\User\.claude\hooks\permission-lifecycle` 也改造成
  junction 指向 repo 內容，讓它跟 `skills/permission-lifecycle` 一樣自動同步；(b) 維持獨立部署，但在
  manifest／`deploy-item.ps1` 補上一種新的檢查邏輯，定期比對這份獨立副本與 repo 來源內容是否一致。
  兩種方向對「`~/.claude/hooks/` 這個目錄到底該不該被 junction 化」有不同的安全性/維運假設（hook
  目錄若整個變成 junction，某些工具鏈或啟動流程是否依賴它是實體目錄尚不確定），agent 不應該自行
  選邊決定並動手改動 `settings.json` 實際掛載的 hook 路徑結構——這屬於會影響**每一次工具呼叫**
  安全攔截機制是否生效的變更，風險等級高，需要使用者本人判斷要選哪個方向、或是否有其他考量
  （例如：是否有意讓 hook 部署路徑刻意獨立於 repo，作為防止 repo 內容被污染就直接影響攔截邏輯的
  隔離設計，而非單純疏漏）。
- 即使只是「先讓 manifest 追蹤現況、不急著改成 junction」這種最小改動，也需要先確認
  `deploy-item.ps1` 對非 junction 部署目標（例如改用純檔案內容比對，像 `type: command` 項目那樣）
  是否已支援，還是需要先擴充腳本——這已經超出單純記錄待辦的範圍，屬於需要規劃的功能開發。

## 建議下一步

使用者決定下列兩個方向之一（或其他方案），再指示 agent 動手：

1. 把 `C:\Users\User\.claude\hooks\permission-lifecycle` 也改造成 junction（比照
   `skills/permission-lifecycle` 的模式），並在 `install-items.json` 新增對應項目，讓
   `/space-verify`／`/space-install` 一併涵蓋這個路徑。
2. 維持獨立部署（如果有意讓 hook 執行路徑與 repo 隔離），但在 manifest 補上一種新的「內容比對」
   檢查項目（比照 `type: command` 的檔案內容比對邏輯），讓 `/space-verify` 至少能偵測到「這份副本
   已經落後 repo 來源」而回報非 `OK`，不再是目前這種完全不檢查、永遠回報過關的狀態。

與 `close-check-rumi` item 5（本機實際部署生效的 hook 副本是過期版本）相關但不是同一項：item 5 記錄的是
「這次觀察到 `hooks/permission-lifecycle` 副本內容過期」這個一次性事實發現，本項記錄的是「manifest
架構本身沒有機制追蹤這個部署路徑」這個結構性缺口——即使 item 5 的版本落差被手動修好，本項描述的
缺口仍然存在，兩者需要分開追蹤、不可合併視為同一項處理掉。

---

**另補充**：本項與同份 `todo-permission-lifecycle-audit-merged-source-20260925.md` 第 119 行「`hooks/`／
`script/` 子目錄遷移不完整」、第 121 行「本機 SKILL.md 版本落後 repo」兩項經核對後確認不重疊——那兩項
記錄的是「已知落後、已知不同步」的具體事實，本項記錄的是「manifest 追蹤機制本身對這個部署路徑完全
視而不見」的結構性缺口，層次不同，故獨立成檔，不併入既有條目。
