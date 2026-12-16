# check_state_items_consistency 把 items/README.md 誤報為 LEFTOVER

來源：2026-12-16 `/auto-project-run` review-2 封存前檢查。

現象：`python3 skills/project-run/script/check_state_items_consistency.py <專案根目錄>` 印 `LEFTOVER: items/README.md`，exit 1。原因是 `archive/` 也有一份 `README.md`，腳本把「檔名去掉前綴後與 archive/ 同名」一律當成已封存卻留在 items/ 的 item。

這兩份 `README.md` 是資料夾說明（`items/README.md`：進行中待辦的放法；`archive/README.md`：封存說明），不是 item，也不在 `STATE.md` 索引。腳本沒有排除資料夾說明檔，所以每次封存前、後的一致性檢查都帶著這條既有發現，要靠人判斷哪些是這次動作造成的。

機制缺口：LEFTOVER 判定沒有排除 `README.md`（資料夾說明檔）；`/project-run` SKILL 第 11 節規定 items/ 底下的檔案都是 item，與 `asset-set` project-kind 慣例放在 `items/`、`archive/` 的 `README.md` 衝突。

方向（待 `/project-run` 以目標 SPEC 逐條確認）：讓檢查腳本不把 `README.md` 當 item；改腳本屬 agent-framework 共用治理檔，開跑前要使用者授權。
