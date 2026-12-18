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

**狀態**：問題與解法已記錄；第 1、2 層待使用者同意後動手，第 3 層待排。
