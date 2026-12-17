# 通用的前置整理只接到當下那支腳本，其他腳本沒吃到

狀態：已完成（2026-12-14）｜日期：2026-12-14｜來源：/game-fix --all nikke 中使用者指正

## 使用者原話
- 「RemotePrepRecover 他不是應該串在 openremote 嗎?／為什麼只有 NIKKE 在用／這樣不合理」
- 「這一類的要放在共用的地方，要讓他通用」
- 「這一次的做法失誤要記錄下來放在 game-fix，存成 item 避免再一次發生」

## 失誤經過
1. 12-01 修「遠端重開後輸入法停注音、Edge 蓋住視窗」。這是遠端機的狀態，跟遊戲無關；函式寫進共用 `utility.py`，但呼叫點只加在 `Nikke.py EnterGameLauncherNew`。
2. 該 item（nikke `todo-2026-12-01-remote-prereq-cmd-ime-edge-after-reboot.md`）寫了「GF2、PokeCard 同樣走 RunCMD，尚未接入」，之後沒人跟進；觀察檢查行只算 Nikke 的事件，5/5 就顯示可晉升。
3. 12-08 PokeCard 為「遠端還沒出現就打啟動指令」另外寫了自己的 `RemoteReadyNew`。
4. 12-14 agent 提晉升（改名、收掉 item）時只查「誰在呼叫」，把「只有 Nikke 呼叫」當成改名安全的理由，沒看出是漏接。

## 成因
修法放在共用檔，但接入點選在「出事的那支腳本」，沒有問：這個前置條件屬於哪一層（遠端機／某遊戲），該層的共用入口是哪個函式。

## 待辦
- game-fix 處理時決定寫進流程的方式（寫在哪、用什麼檢查抓得到）。

## 處理內容（2026-12-14）
- 程式面：產生本 item 的那一輪已改好——共用 `libs\utility.sikuli\utility.py` 的 `RunCMDNew` 在 `RemotePrep` 步驟呼叫 `RemotePrepRecover`，所有 `RunCMD` 呼叫端都吃到。
- 流程面：`skills/game-fix/SKILL.md` 流程表第 3 列加分層判斷——加前置或復原時，先判斷屬遠端機層還是某遊戲層；遠端機層接在共用入口（`OpenRemote`／`RunCMD`），不接在出事的那支腳本。`SPEC-game-fix.md` §3 同步，原話見 `skills/game-fix/history/requirements-raw.md` 2026-12-14 節。
- 相關重疊：PokeCard `RemoteReadyNew` 與共用 `RunCMD` 前置重疊，屬遊戲內容，記在 pokecard `items/todo-launch-cmd-sent-while-remote-not-on-screen-20261208.md`，本次不改碼。
- 紀錄：`plans/game-fix-wiring-order-20261214/`。
