# 徹底整理本地端資料夾，避免路徑名稱被誤解

**狀態**：待辦（2026-12-18 建立）
**來源**：使用者 2026-12-18 原話：「會發生這個問題也是因為原本的路徑還保留　要徹底重新整理本地端的資料夾狀況　避免路徑名稱被誤解　這個也做成一個 item 處理」

**起因**：使用者給記錄位置時沿用了已停用的 `workflow-backup` 路徑，因為本機還留著該資料夾與同名的路徑引用，新舊來源容易混淆。

**範圍與做法**
1. 唯讀盤點本機工作根目錄與 `~/.claude/` 下所有頂層資料夾，列出每個的用途與是否仍在使用，給使用者確認。
2. 對已停用的資料夾（`workflow-backup` 等）：確認內容都已在三個 repo 之後，搬到明確命名的封存位置或移除；動作前逐個向使用者確認。
3. 清除仍指向舊路徑的引用：`settings.json` 內兩條 `workflow-backup` 權限規則、各專案文件與 memory 中的舊路徑（記憶中已有「三個 repo」那條，要同步更新）。
4. 在 `machine-env/ENV.md`（本機）記下現在有效的資料夾對照，並在 CLAUDE.md「資產來源」旁註明舊路徑已不存在。

**完成標準**：本機不再有名稱會讓人誤認為仍在使用的舊資料夾；全域設定與專案文件搜尋舊路徑為 0 筆（保留的歷史紀錄除外並註明）。

## 實際發生的案例與根因（2026-12-18，使用者原話：「像上面這種問題讓我很難管理專案　幫我找徹底解決方案」「把問題和解法記錄在item」）

**案例**：另一個 session 要對漫畫專案跑 `/project-systematize`，停下來問使用者三選一：它說漫畫專案「只存在」舊的 `workflow-backup` 路徑、三個 repo 搜不到 `STATE.md`，而 CLAUDE.md 禁止讀寫該資料夾，所以動不了。

**查證結果（以磁碟實際狀態為準）**
- 漫畫專案真身在 agent-space-rumi 的 `project/repeatable/web-station/comic`，舊路徑 `workflow-backup\project\repeatable\web-station\comic` 只是指向它的 junction（2026-12-17 搬家時留下）。`workflow-backup\project\` 下除 `pokecard` 外全是這種 junction。
- 搜不到 `STATE.md` 是因為漫畫專案是 INDEX-fronted（根目錄 `INDEX.md`，本來就沒有 `STATE.md`），不是檔案不見。那個 session 沒有解析 junction，把舊路徑當成真身。
- 仍有真實內容只在 workflow-backup：`C:\ClaudeCode\work-script` 是 junction，真身在 `workflow-backup\work-script`（排程與腳本在用）；`pokecard` 專案在原位。
- agent-space-rumi 內仍有約 83 個檔案寫著 `workflow-backup`，多數是 USER-PROMPT 原話與歷史記錄。

**根因**：舊路徑還在磁碟上、文件內文也還寫著，CLAUDE.md 只寫「不要用 workflow-backup」，沒寫「專案現在在哪」。session 手上只有舊路徑，就走進去，被規則擋下，再回頭問使用者。禁止規則擋得住動作，沒有給出路。

**解法（三層）**
1. 給出路：CLAUDE.md「資產來源」補一句對照：專案在 `~/.claude/agent-space-rumi/project/`，舊路徑 `workflow-backup\project\...` 改讀這裡，看到 junction 先解析。（要改使用者的全域檔，需使用者同意）
2. 拿掉誘餌：移除 `workflow-backup\project\` 下指向 agent-space-rumi 的 junction，讓舊路徑直接失效；只刪連結，不動真身。（要在 workflow-backup 內動手，需使用者同意）
3. 搬完剩下的真實內容：`work-script`（要處理排程與腳本對路徑的依賴）與 `pokecard`。工作量大，與上面兩層分開做，本 item 的「範圍與做法」第 2 步涵蓋它。

活文件（各專案 AGENT.md、STATE 等）內的舊路徑，等整理該專案時順手改；USER-PROMPT 與歷史記錄不改。

**狀態**：問題與解法已記錄；範圍已更正為所有專案（見下一段）。

## 範圍更正：要解決所有專案，不只漫畫（2026-12-19，使用者原話：「workflow-backup這個問題　我不只是要解決漫畫專案　我是要解決所有的專案」）

上一段把漫畫當成案例，解法也以漫畫為例；實際範圍是 workflow-backup 底下所有專案。盤點（2026-12-19，唯讀）：

| 項目 | 現況 |
|---|---|
| `workflow-backup\project\` 的專案 | 26 個舊路徑（含整個 `one-shot`）全是 junction，都指向 agent-space-rumi 的同路徑，真身已在三個 repo |
| `pokecard` | 唯一還是真實內容（約 182 個檔案，items 約 106 個、archive、evidence），agent-space-rumi 內沒有 |
| agent-space-rumi 的 `machine-env` | 舊路徑下沒有對應 junction（本機專用、不入 git，正常） |
| 專案內文 | 約 83 個檔案仍寫 `workflow-backup`，多數是 USER-PROMPT 原話與歷史記錄 |
| `C:\ClaudeCode\work-script` | junction，真身在 `workflow-backup\work-script`（約 25000 個檔案，排程與腳本在用） |
| 專案以外的舊路徑 | `skills\` 50 個 junction，另有 `_inbox`、`_registry` 是真實內容；`commands\`、`agents\`、`knowledge\`、`settings\`、`llm-wiki\`、`plans\`、`desktop-tools\`、`archive\` 為真實內容（`commands\`、`agents\` 內容是否已在三個 repo，動手前要逐個比對） |

**因此解法對所有專案適用，且有兩處要調整**
1. CLAUDE.md 的對照不寫「某專案在某路徑」，只寫規則：專案一律在 `~/.claude/agent-space-rumi/project/` 下用專案名稱找，不再用舊路徑；看到 junction 先解析真身。這樣不論之後專案資料夾層級怎麼改（見 `todo-space-rumi-project-classify.md` 拿掉 one-shot／repeatable 層），對照都不會再過期。
2. 移除舊路徑 junction 要涵蓋全部 26 個專案與 `one-shot`，一次處理完，不是只刪漫畫；`pokecard` 先搬進 agent-space-rumi 再刪，不能直接刪。

**動手順序**：(a) `pokecard` 搬進 agent-space-rumi 並確認內容一致 → (b) 移除 26 個專案舊路徑 junction → (c) CLAUDE.md 補規則 → (d) `work-script` 與專案以外的資料夾，另列步驟逐個確認後搬或封存。(a)(b)(c) 動到 workflow-backup 與全域 CLAUDE.md，先取得使用者同意。

**完成標準補充**：workflow-backup 下沒有任何專案路徑；任何專案在 agent-space-rumi 以名稱找得到，且 session 不會再因舊路徑停下來問使用者。

## 進度：步驟 (a) pokecard 已搬（2026-12-19，使用者原話：「好，先搬 pokecard」）

- `pokecard` 已從 `workflow-backup` 搬到 agent-space-rumi 的 `project/repeatable/game-automation/pokecard`（用 mv，同一顆磁碟）。搬前搬後各算 182 個檔案的 md5，逐檔一致。
- 舊路徑已不存在；workflow-backup 的 git 工作樹會顯示這些檔案被刪除，未提交，那個 repo 已停用，不處理。
- 搬後掃描：29 個檔案含 NAS IP 共 48 處（其餘 email、帳號、主機名為 0）。agent-space-rumi 是公開 repo，推上去前要先把 NAS IP 換成占位符（`<NAS-IP>`、`\\<NAS-SMB>` 形式，與其他資產一致）。
- 現況：pokecard 只在本機，尚未換占位符、尚未提交、尚未推上 GitHub。換占位符與推送的動作被自動模式的敏感資訊檢查擋下，待使用者放行。
- 下一步：放行後換占位符、提交、推上 GitHub；再做 (b) 移除 26 個專案舊路徑 junction、(c) CLAUDE.md 補規則。

### 步驟 (a) 完成（2026-12-19）

NAS IP 已換成占位符（29 個檔案、48 處；換完後 email、帳號、主機名、NAS IP 掃描皆為 0），`pokecard` 共 182 個檔案已提交並推上 GitHub（`9afa8116`）。下一步：(b) 移除 26 個專案舊路徑 junction，(c) CLAUDE.md 補規則，兩者仍待使用者同意。

### 步驟 (b) 完成（2026-12-19，使用者原話：「好，做 (b)，移除 26 個舊路徑 junction」）

- 實際共 27 個 junction（26 個專案 + `one-shot`），全部用單純的目錄刪除指令移除（不帶遞迴旗標，只會刪連結本身）；`workflow-backup\project\` 現在只剩空資料夾骨架，沒有任何檔案。
- agent-space-rumi 的專案檔案移除前後都是 4133 個，真身未受影響。

### 使用者提議：整個 workflow-backup 資料夾直接封存（2026-12-19，原話：「是不是能夠乾脆一點把workflow-backup資料夾整個封存」）

整包封存可行，且是 (d) 的收尾方式；封存前要先處理這些仍在被用的東西（2026-12-19 唯讀盤點）：
1. `work-script`：`C:\ClaudeCode\work-script` junction 指向它，約 25000 個檔案，`settings.json` 與排程仍引用，必須先搬走並改引用。
2. `commands\game-shared-change-guard.md`：`~/.claude/commands` 與三個 repo 都找不到，其餘 commands 與 3 個 agents 已有副本。
3. 沒有新位置的內容：`llm-wiki`（271 檔）、`plans`（1048 檔）、`desktop-tools`（36 檔）、`TAXONOMY`、`CONTRACT`、`TODO.md`。使用者 2026-12-17 說「用不到就不搬」，封存等於放棄；需使用者確認這些真的不要，還是各搬去哪。
4. `skills\_inbox\game-scheduler` 指向 Dropbox，不在三個 repo 內，確認不要再用。

封存方式：整個資料夾改名為明確的封存名稱，放在不會被誤讀的位置，並在 CLAUDE.md 註明「已封存、不可讀寫」。

## 進度 2026-12-19（第三批）

- llm-wiki、desktop-tools 已搬進 agent-knowledge（commit `bdf7eee`，個資已換佔位符，已推送）。
- 107 份舊 plans 已分到各專案：有 `(done)` 或全 GREEN 的進 `archive/done-*`，其餘進 `items/todo-*`；多數 plan 沒有 status 記錄，標「完成與否待判定」，沒有猜成完成。證據文字檔在各專案 `runtime/plan-evidence/`，圖片與超過 1 MB 的檔案沒帶入。
- 舊 `TODO.md` 97 條依性質拆成 `oldtodo-<行號>` item（待辦進 `items/`、已完成進 `archive/`）；兩條個人提醒放 `project/one-shot/20261219-old-todo-reminders`。
- TAXONOMY、CONTRACT 與兩個 rules.json 封存在 asset-set `runtime/legacy-archived/`。skill 內仍以名字引用它們的地方（claude-backup、delegation-enhance、gemini-cli-deploy、start-mission、asset-set、close-session-check、project-run 等）尚未改。
- 以上全部在 agent-space-rumi commit `8061d05f`，已推送。
- 舊檔 `TODO.md` 的 CWA API key 條目已進 commute-weather，內文已掃描無金鑰字串；該 key 已進舊 git 歷史需換發仍是待辦。
- 掃描時發現 comic、overview、todo-page、gf2、nikke 的既有 STATE/INDEX 仍有 NAS IP 與 `\\<NAS>` 路徑（先前就存在，公開 repo），需另外清。
- 仍擋住整個舊資料夾封存：`work-script`、`commands\game-shared-change-guard.md`、`skills\_inbox\game-scheduler`，以及 CLAUDE.md 標示封存與改名（需使用者同意）。
