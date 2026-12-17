# 讓 /game-log-review 能發現「關鍵功能沒完成」（取代失敗通報）

> 來源：使用者 2026-11-22 對「為什麼沒有通報」的裁示：「做成 Game-log-review 會發現有問題的設計」。起因見 `todo-pvprookie-enter-arena-wait-failed-1122.md`。

## 現況（事實）
- 目前沒有任何失敗通報；早班新人競技場沒打滿 5 場，只能靠人去讀 log 才看到。
- `/game-log-review` §1 只看 Start／End、Real errors、hotspots，沒有「某功能該出現的完成標記有沒有出現」這一項。

## 設計方向（未動手、未驗證）
1. 建「關鍵功能 → 完成標記」對照表，放在專案常駐文件（`agent/AGENT.md` 或 STATE），不放 item。例：新人競技場＝`PVProokie_Daily 5 battles done`。
2. `/game-log-review` 逐日、逐輪核對標記有無出現，缺漏列為異常並記進 item。
3. 標記清單由使用者確認後才寫進 skill。

## 待裁示
- 哪些功能算「關鍵」、各自的完成標記是什麼（要逐一對照 Nikke.py 的印出條件，不憑印象）。
- 是否同意改 `/game-log-review` skill 本身（使用者的流程設定）。


## 裁示 2026-12-03（/game-fix --all 階段 B）
使用者選「做，用建議清單（建議）」。清單：攔截戰 DailyDone/battle 5、任務領取、方舟排名、InfinitePass、郵件與成就、冠軍競技場、特殊競技場 battle 次數；缺漏或次數超過就列異常。寫進 game-log-review skill，完成字串依 Nikke.py 實際印出條件逐一核對後寫入。未動手。

## 2026-12-04 已寫入
- 對照表：`agent/LOG-COMPLETION-MARKERS.md`；`/game-log-review` 加規則 9 指向它。
- 限制：方舟排名的 log 只在函式開頭印，無法由 log 證明領到；InfinitePass、郵件與成就同樣沒有「領取成功」字串（表內「只代表什麼」欄）。
- 尚未經一次實際 `/game-log-review nikke` 使用驗證。

## 2026-12-12 /game-fix --all 查證
本輪 /game-log-review nikke 已依 LOG-COMPLETION-MARKERS 實際核對過一次。
