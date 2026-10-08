# item 97：【預防方向】agent-space-rumi 本機 clone 反覆 DIVERGED

**優先權**：中

來源：2026-10-08 逐條處理 items/ 時的「先想怎麼讓問題不要出現」步驟，彙整 item 55、57、58、64、74 的共同根因。

## 現象

本機 clone 無法直接 push，卻常被拿去測試合併或 commit，造成與 NAS／上游一再分歧、STATE.md 衝突。

## 為什麼 agent 不能直接處理

改變『本機 clone 角色』是流程規範，需使用者裁示。

## 建議下一步

預防方向：本機 clone 設為唯讀鏡像——只做 `fetch`＋`reset --hard origin/master`（在確認無自己未推送內容後），一切修改走 NAS 端；close-check 步驟 4 改為『只對齊、不測試合併、不 commit』。
