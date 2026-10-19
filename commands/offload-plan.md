---
description: 分析一支 slash command／skill 的每個步驟，判定哪些改成腳本、哪些交給本地 AI、哪些維持 Claude；依驗收性質與依賴拆成 item 寫進 token-saving，最後產出可直接貼給另一個 session 執行的 /project-run-local prompt。
argument-hint: <command 名稱或原始檔路徑，例如 close-check-rumi、/auto-project-run> [額外焦點，例如「只看步驟 5」]
---

# /offload-plan

分析目標 command 的步驟，規劃哪些可以「做成腳本」、哪些可以「交給本地／免費 AI」，把規劃寫成 item，並產出 `/project-run-local` prompt。

**本 command 只做規劃，不執行目標 command，也不修改它**。腳本與轉換的實作交給產出的 prompt，在另一個 session 執行。

item 一律寫進 `/home/jenkins/agent-workspace/asset-maintain/token-saving`（下稱 token-saving）。執行中不停下來問使用者；判斷不了的事寫進最後輸出的「待你確認的落差」。

## 參數

- 第一個參數：目標 command 或 skill。
  - 給名稱時，到 agent-space-rumi `install/manifest/install-items.json` 找 `source_subpath`，讀原始檔。
  - 找不到時，再找 agent-framework 的 skill 或 command。
  - 不讀 `~/.claude/commands/` 的部署副本，它可能是舊版。
- 其餘文字（可省略）：焦點，例如只看某幾個步驟。原文帶進 item 的「來源」。

## 0. 蒐集現況

1. 讀目標原始檔，逐步列出每個步驟實際要讀什麼、做什麼。
2. 對每個要讀的東西量大小，用 bytes 或檔案數。這是排優先順序的依據，數字寫進 item 的「現象」。例如 items 目錄 108 KB、STATE.md 204 KB，合計約 8 萬 token。
3. 找既有腳本，能沿用就沿用，不重寫：
   - `synology-agent-script`（`git-sync-status`／`ff`／`test-merge`／`upload-ahead` 等）
   - 目標自己的 skill 底下的 `script/`
   - framework-verify／space-verify 這類本身就是腳本的步驟
4. 讀 token-saving 的 `STATE.md` 與 `items/`。已有同一目標的 item 時，補進該 item（文末追加並標日期），不重複開。
5. 依 CLAUDE.md 規則查 wiki，看有沒有相關的踩雷或既有決策。

## 1. 逐步分類

每個步驟歸入以下其一，必要時把同一步驟拆成兩半分別歸類（例如「掃描用腳本，改動維持 Claude」）。

| 分類 | 判準 |
|---|---|
| **腳本** | 規則在 command 裡已寫成固定判準、不需要判斷；結果能用預期輸出逐列比對 |
| **本地 AI** | 要讀大量文字，但工作是摘錄、分類，或照原文抄寫成固定結構，不需要判斷；結果只能驗格式和出處 |
| **維持 Claude** | 需要判斷；牽涉安全（例如是否新增 allow rule）；整合回報；或內容本來就在 Claude 的上下文裡，交出去也省不到 token |
| **不動** | 本來就是腳本 |

所有分類都要套用的限制：

- **改動動作不交給腳本做決定**：commit、push、ff、建分支、刪檔、封存，腳本最多產出狀態表和建議動作，由 Claude 依表執行。要不要做、對誰做，由 Claude 決定；腳本只接受呼叫端明確指定的目標（例如封存腳本只搬 Claude 指定的 slug）。
- **本地 AI 的結果不能直接拿來做不可逆動作**：例如依摘要或轉換結果封存前，Claude 必須回頭讀原文確認。這條要寫進 item 和目標 command。
- 改用腳本或本地 AI 後，省下的上下文不足以抵銷維護成本的步驟，維持原樣，並在輸出寫一句理由。

## 2. 拆成 item

依以下規則決定 item 數量：

1. **驗收性質不同就拆開**：腳本 item 和本地 AI item 一律分開。前者可以逐列比對；後者只能驗格式和出處。
2. **有格式依賴就拆開**：B 依賴 A 定義的格式或清單時，A 單獨成一項，B 註明「前置」。
3. 同一個 skill 落點、彼此沒有依賴的多支腳本，可以合成一項，每支腳本各是一個 `/project-run-local` 任務。
4. 依效益排序：省下最多上下文、或能解鎖其他項目的排前面。

每個 item 用以下結構寫成 `items/todo-<target>-<slug>.md`：

- 標頭：`**狀態**`（有前置就寫明）、`**記錄日期**`、`**來源**`（指到 `USER-PROMPT.md` 的日期與原話）、`**相關**`。
- `## 現象`：步驟 0 量到的大小、目前每次執行要花的工具呼叫或 token，以及為什麼它不需要判斷。
- `## 要做的事`：每支腳本的輸入、輸出欄位，以及接進目標 command 的哪個步驟、怎麼接。
- `## 限制`，固定包含：
  - 語言：Python 3 標準函式庫，純 ASCII；本機 Windows（python 3.12）與 NAS（python3 3.11）中，實際會跑的那邊要能執行。
  - 落點：預設 agent-space-rumi `skill/<target>/` 或 `skill/<target>-<用途>/`，腳本放 `script/`、測試放 `tests/`；manifest 加 `type: skill`。最小 asset-set 外殼由呼叫端用 `/asset-set` 建。
  - 分工：腳本由 `/project-run-local` 交給本地／免費模型寫；假資料和 check.sh 由規劃端（Claude）寫，不交給模型；目標 command、manifest 的修改由呼叫端做。
  - 本地 AI 的執行期工作用 `prl.sh run` 排隊，不由 Claude 接手。分批時每批不超過 20000 bytes、250 行（`prl.sh lint` 上限）。
  - 唯讀限制與第 1 節的改動規則。
- `## Done criteria`，固定包含：
  - 經 `/project-run-local` 產出並通過 `prl.sh verify`。
  - 對真實資料試跑一次，寫明比對對象（例如列數等於項目數、分類與人工判斷一致）。
  - 本地 AI item 要加：抽查 N 項，內容與原文一致。
  - 目標 command 已改成先跑腳本；agent-space-rumi 已發布；`/space-verify` 顯示 OK。
  - Session Log 記錄：成品、驗收結果、失敗原因、重試次數、Claude 端用量（用 `delegate/_tools/token-window.py` 量），以及改版前後的 context 增量或工具呼叫數。
- `## State Tracker`、`## Session Log`：開項當天寫一則，記下拆項的理由。

`STATE.md` 待辦表每個 item 加一列，`USER-PROMPT.md` 加使用者這次的原話。

## 3. 發布

用 `synology-git-backend` 發布 token-saving 的變更（agent-workspace），只帶這次動過的路徑。不碰別人的未提交內容。

## 4. 輸出

依序輸出：

1. **步驟分類表**：步驟｜改法｜原因。最吃上下文的步驟要附上量到的大小。
2. **拆項**：每個 item 的連結、建議順序、做法一句，以及拆開的理由。同一個 skill 落點的項目註明「依序做，不要並行」。
3. **待你確認的落差**（沒有就寫「無」）。
4. **每個 item 一段可複製的 prompt**：有前置的標明「等 ① 完成再貼」。每段內容自足，所有路徑用 NAS 絕對路徑，格式如下：

```
/project-run-local
<item 的 NAS 絕對路徑>
處理這一項：<一句話目標>
<前置確認：<前置 item> 已完成。沒完成就停下回報，不要開始。（沒有前置就省略）>
目標 command 原始檔在 <repo 路徑>（本機 clone 在 <路徑>），不要直接改部署副本。
分工：
- <腳本／轉換> 由本地或免費模型寫或做，一支一個任務。
- 你負責寫假資料和 check.sh，不交給模型。假資料要涵蓋 <每種預期結果與邊界情況>；先用一個好樣本、一個壞樣本試過 check.sh，確認分得出好壞。
- skill 外殼用 /asset-set 建；manifest 和目標 command 的修改由你自己做。
限制：<唯讀範圍、改動動作留給 Claude、語言與執行環境>
完成後：
- 對真實資料試跑：<比對對象>
- 在該 item 的 Session Log 記下成品、驗收結果、失敗原因、重試次數、Claude 端用量（用 token-window.py 量）。
- 用 synology-git-backend 發布，只帶明確的路徑清單。發布後跑 /space-verify，確認結果是 OK。
```
