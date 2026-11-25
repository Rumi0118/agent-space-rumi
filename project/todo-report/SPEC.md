# SPEC

## 網頁

### SynoCam to SynoCI Peer Review 參考頁

- 用途：Yuki 幫 Rumi 寫 peer review 時參考，可直接點開各對話、文件、git 連結（2026-11-24 使用者要求，依 `agent-knowledge/tools/web-builder` 製作）。
- 內容方向（使用者裁示）：SynoCam 開發幾乎是 Yuki 出力，Rumi 是協助角色，語氣不誇大；重點放在「Rumi 寫 code、Yuki review」。定位是給 Yuki 填問卷用的素材，寫實際工作內容（git 改動：做了哪些功能、改了什麼），不寫對話往來。
- 網址：http://10.17.173.1/Rumi_tmp/synoci-peer-review/index.html（給別人的連結一律寫到 `index.html`，只寫到資料夾的話別人的電腦打不開）
- 存放位置：`\\10.17.173.1\web\Rumi_tmp\synoci-peer-review\index.html`（目標端，跟 queue-status 同一處）；專案內存一份相同的 `web/synoci-peer-review/index.html`，改網頁時兩處一起更新。
- 形式：單一靜態 HTML，沒有排程、背景工作或登入資料，所以不需要 credential-security。
- 內容來源：整理稿 `reports/2026-peer-review-synoci-yuki.md`；頁尾有資料來源連結，頁內「連結清單」列出原始對話（DM 36755、頻道 353735）、會議記錄、申請書、規格、python-synocamlib。
- 更新方式：先改整理稿，再照它改 HTML、複製到上方位置，用 `curl` 抓網址跟本機檔比對是否一致。
- 限制：已排除對話中的帳號密碼；每次更新前都要掃一次密碼字串。
