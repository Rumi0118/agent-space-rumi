# item.md 為 CRLF 時缺少保留換行的編輯工具，每次都要手寫 Python 二進位讀改寫

## 現象

2026-11-18 的 auto-project-run 中，project-running-maintain 的 item.md（CRLF 換行）要補 Session Log／State Tracker／Contract 時，Edit 工具比對不到字串，只能每次臨時手寫 Python：二進位讀入 → 正規化成 LF → 取代 → 以 CRLF 寫回。同一個手法本 session 重複使用多次，每次都耗一輪撰寫與驗證的 token。

## 這是不需要 LLM 介入的固定動作

動作固定：給檔案、舊字串、新字串，保留原檔換行風格後取代，並確認恰好取代一處。

## 建議下一步

在 `synology-agent-script` 加一個 action（或 skills 的 script），參數：`-File`、`-Old`／`-OldFile`、`-New`／`-NewFile`；行為：偵測原檔換行，比對時正規化，寫回時還原原風格，取代次數不等於 1 就失敗。完成後各專案的 item 寫入改走這個 action，不再手寫 Python。

提出日期：2026-11-18
