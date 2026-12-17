# F5 — 空白 SikuliX IDE 長期存活（誤判為搶焦點風險，已澄清非異常）

**狀態**：已完成（accept）
**發現日期**：2026-08-28（2026-09-08 結案）

## 內容（原 `RESUME.md` F5 + F5 結案補記逐字保留）

空白 SikuliX IDE（`javaw.exe -jar sikulix.jar` 無 `-r`）長期存活——08-28 校對時 PID 6508（16hr）、09-08 23:24 重查是 PID 13268（存活起於 09-05，已 3 天）。

**09-08 結案補記**：查 PokeCard F10 諮詢時重新看到這個空白 IDE，一度把它當「搶焦點」風險回報給 PokeCard。回頭核對 `../game-scheduler/runtime/PROCESS_LOG.md` 才發現：使用者已於同一天 09-08 09:36 跟 game-scheduler 那個 session 澄清過——這個 process 是使用者自己用來看 code／截圖的工具，是刻意開著的，不是殘留或異常，`game-scheduler` 那份文件已經把「開著本身就是問題」這個誤判更正掉了。

`game-scheduler/agent/PROJECT.md` §8 記載的風險描述仍然成立、不衝突：打包衝突／點擊失準只在有人嘗試對同一份 `.sikuli` 打包部署，或它剛好搶走滑鼠鍵盤控制權時才會真的撞到，不是「IDE 開著」本身就是問題。GF2 這邊唯一要延續的規則是 `agent/AGENT.md` P2：改 `GF2.py`／重打包 `.skl` 前，一律先檢查它在不在——如果在，按 P2 先問使用者，不要自己決定殺掉；平常它單純開著不影響 GF2 運作，不需要通報或處理。

已回頭修正告知 PokeCard 那則訊息裡的錯誤前提（cross-session 訊息）。

**disposition**：accept，不用使用者裁示殺不殺。
