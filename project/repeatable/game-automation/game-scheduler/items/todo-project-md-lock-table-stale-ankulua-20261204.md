# game-scheduler PROJECT.md 的腳本鎖盤點表過期

2026-12-04 simply-check 時發現（來自 Ankulua-gf 對話）：`agent/PROJECT.md` 第 103 行附近的 2026-08-29 盤點表寫 `Ankulua.py` 沒有 wait／lock／release；現行 `Ankulua.sikuli\Ankulua.py` 第 109、111、160 行三者都有。其他腳本那幾列本次未核對。
