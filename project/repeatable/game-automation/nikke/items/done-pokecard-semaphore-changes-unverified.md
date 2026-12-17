# common.py Semaphore/CheckDailyFinish 改動（PokeCard 主導）尚未親自驗證

**狀態**：待辦（open，跟 Nikke 無直接關係，但共用 `common.py`，值得知道）
**發現日期**：2026-09-07

## 內容

PokeCard session 9/7 通知：`common.py` 的 `Semaphore`/`CheckDailyFinish` 又改過兩次（`141b5e4`/`26f6253`），對方稱不影響 Nikke，我方尚未親自驗證。

## 待辦

下次觸碰到 `common.py` 相關功能，或 Nikke 出現跟 semaphore/每日重置判斷有關的異常時，回頭核對這兩個 commit 對 Nikke 是否真的無影響。不急，被動等待即可。

## 2026-12-04 /game-fix 收尾
- 結案：09-07 至今 Nikke 每日排程持續使用 Semaphore／CheckDailyFinish；11-18～12-04 的每日任務完成判定與鎖流程在 log 中正常運作。
