# item.md 區段替換改成固定腳本：以行首 heading 定位，不用 `find`

## 現象

2026-11-09 project-running-maintain 的 gate-maintain-6 item，更新 `## State Tracker` 區段時，agent 用 Python `t.find('## State Tracker')` 定位。該標題字串同時出現在 `## Contract` 內文，結果蓋掉 Contract 內容；是 check-gate-ready（inv-1、inv-3、inv-9）才抓到，之後從 `git show HEAD:` 還原。這類「把 item.md 某個二級標題區段整段換成新文字」的動作每個 item 每輪都做，目前都靠 agent 臨場寫 Python。

## 為什麼不需要 LLM

輸入是 item 路徑、標題名稱、新內容檔；動作是以 `(?m)^## <標題>\s*$` 找到區段起點、下一個行首 `## ` 為終點、保留 CRLF（`newline=''`、`encoding='utf-8'`）、只換這一段、找不到或找到多個就失敗。完全機械、可驗收。

## 建議下一步

- 在 `synology-agent-script`（或 project-run 的 script 目錄，由維護者裁定歸屬）提供 `replace-section` 類動作：`-ItemPath`、`-Heading`、`-BodyFile`；標題零個或多個匹配時 exit 非 0 且不寫檔。
- 測試：標題文字同時出現在另一區段內文（行中、非行首）時只換行首那一段；CRLF 檔換完仍是 CRLF；其餘區段位元組不變。
- 相關：`[[project-running-maintain]]` 的 gate-maintain-6 item 待辦裁決段記有當次事故。
