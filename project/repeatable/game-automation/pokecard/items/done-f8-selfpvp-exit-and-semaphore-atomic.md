# F8：self_pvp卡死修復 + common.py Semaphore原子化（跨專案）

**狀態**：已完成（F8本身尚未經真實情境驗證，見交棒）
**記錄日期**：2026-09-06

## 內容

使用者回報PokeCard卡死5.5小時。根因：account2因`BackTitle`連續20分鐘失敗觸發`HOME_TIMEOUT`→`STATUS_EXIT`→`handle_exit()`對`self_pvp`一律轉`STATUS_IDLE`（沒區分是否win_target已達成）→account2永久卡idle→account1需雙帳號同時`BATTLE_SELF_READY`才能開戰，單獨無效循環。

修改`handle_exit()`：只在`win_count>=win_target`才進IDLE，否則回`STATUS_ENTER`重試（F8，commit`29885df`）。同時把`common.Semaphore("lock")`從盲寫`open(file,'w').write()`改成`os.open(O_CREAT|O_EXCL)`原子性獨佔建立（commit`01d900c`，**跨專案影響Nikke/GF2**——事後才發現違反AGENT.md規則5未走升級程序，已跨session通知）。

派獨立subagent審核兩個修復：common.py判CORRECT（另抓到`except OSError`未分錯誤類型的小問題，已修）；F8判**CORRECT-BUT-INCOMPLETE**，抓到兩個遺漏：(a)沒分辨`reboot_count>3`終點跟其他退出，會製造無窮迴圈；(b)回ENTER沒重置`secondary_timeout`。兩點已修正（commit`4766f34`）——這是本專案第三次獨立review抓到修復者自己沒看到的問題。

同時查出11:34-11:50 Nikke/PokeCard同時搶鎖的時序矛盾未查清；後續Nikke session回覆確認是他們自己的樣板圖問題（F14），跟本次common.py修復無關，但修復本身仍成立、值得保留。
