# F10根因由使用者親自定案：BackTitle()回傳值未檢查 + 修復第一輪

**狀態**：已完成
**記錄日期**：2026-09-09（續）

## 內容

第5次重現終於拿到截圖證據（account1卡在「朋友的收藏」瀏覽子頁面）後，使用者自己比對Nikke.py與PokeCard.py的`BackTitle()`實作，親自定案根因：PokeCard的`BackTitle()`是單次嘗試就回傳，不像Nikke/GF2用`while`迴圈跑到真的回到標題才返回；這個迴圈式重試被包在`handle_home()`裡，其他handler沒有比照辦理。

第一次修復（commit`d88628a`）：`handle_friend_click`/`handle_daily_get`改成檢查`BackTitle(acc)`回傳值，`True`才推進狀態。commit message誤判`handle_daily_reward`/`handle_mail_receive`不受影響。

第一輪獨立審核回報**CORRECT-BUT-INCOMPLETE**，抓到兩個遺漏：Gap A（`daily_reward()`內部自己呼叫`BackTitle`但丟棄回傳值，無條件`return True`，同一類缺陷）；Gap B（較嚴重，livelock風險——`friend_click()`不管`BackTitle`有沒有成功都無條件點進好友列表，會把卡住的帳號拖回原地）。續修（commit`bb3216d`）：`friend_click()`先確認`BackTitle`成功才繼續；`daily_reward()`改成每次都呼叫`BackTitle`並直接把回傳值當自己的回傳值。

工作區裡跟本次無關的`self_pvp_win`/`RunSelfPVP(25)` WIP仍未commit，每次靠reverse-patch隔離。
