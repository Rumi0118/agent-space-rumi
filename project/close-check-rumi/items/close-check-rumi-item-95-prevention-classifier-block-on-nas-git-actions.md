# item 95：【預防方向】auto-mode 分類器反覆擋下 NAS commit／push／archive 動作

**優先權**：中

來源：2026-10-08 逐條處理 items/ 時的「先想怎麼讓問題不要出現」步驟，彙整 item 54、58、59、61、64、65 的共同根因。

## 現象

同類動作（NAS 原生 git commit+push、archive-move 大量檔案、改自己的 command 檔）每輪被分類器以 Modify Shared Resources／Irreversible Local Destruction／Self-Modification 擋下，每次都要使用者臨時授權。

## 為什麼 agent 不能直接處理

分類器規則與使用者權限設定屬使用者自己的安全邊界，agent 不能自行放寬或繞過。

## 建議下一步

預防方向：
1. 把 NAS 發布統一走單一已授權入口（synology-git-backend publish），不要臨時組 ssh git 指令，讓使用者可為該入口一次性建立 allow 規則。
2. 動作前先把「會被擋的動作清單」整批列給使用者一次授權（見 feedback：多個手動操作一次問完）。
3. 大量封存改用「先產生清單＋dry-run 摘要，使用者確認後一次執行」，避免被判為不可逆破壞。
4. 使用者可評估在 settings 為 publish 入口加 allow rule（由使用者自行決定）。
