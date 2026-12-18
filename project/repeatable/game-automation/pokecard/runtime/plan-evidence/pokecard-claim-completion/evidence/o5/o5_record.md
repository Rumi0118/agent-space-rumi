# o5_record.md（O5a 空集合核對表；E3–E5）

只陳述事實。依據：Contract O5a「直接證據成因」凍結定義＝同一時間點的 (1)畫面截圖 (2)log 行 (3)可被證偽的預測，三者齊備才算；缺任一不算成因，該 finding 的 disposition 依 R4 只能 defer（R4 答案原文：「可以擱置，可能不改任何程式（Recommended）」）。

## 1. 覆蓋範圍
O5a covers＝O3 finding 表中 disposition＝fix 者（含自 O1 重列的 mail_receive finding）。範圍內的 finding 共 10 個：O3 的 F1–F7（7 個）＋ O1 中函式為 mail_receive 的 3 個（O1-05、O1-07、O1-16；於 `..\mail_probe\trial_table.md` §6 重列，disposition 與 O1 相同＝defer）。

## 2. 成因三件套核對表（逐 finding；Y＝在同一時間點齊備，N＝缺）
| finding | (1) 同時點截圖 | (2) 同時點 log 行 | (3) 可證偽預測（已設計並測過） | 三件套齊備 | disposition | 備註 |
|---|---|---|---|---|---|---|
| F1 | Y（`t1/t2/t6_*_pre.png` 空白） | Y（`probe_log.txt` panel_secs） | N（沒有機制假設可預測；本次無法在可領狀態下重現） | 否 | defer（R4） | 空白首屏的出現是事實；沒有成因 |
| F2 | Y（存檔 `_pre` 與腳本量測不一致） | Y（`trials_raw.jsonl`） | N | 否 | accept（探針缺陷，已揭露） | 腳本量測順序問題；不影響 6 列分類 |
| F3 | Y（`*_post30.png` 領取紀錄分頁） | Y（`trials_raw.jsonl` claim_rect） | N | 否 | accept（探針缺陷，已揭露） | 同 unverified.md U5 |
| F4 | Y（`t4/t5_*_post30.png`） | Y | N | 否 | accept | 與空信箱一致 |
| F5 | Y | Y | N | 否 | defer（R4） | 同 F1 |
| F6 | Y（全部暗態） | Y（`claim_teal` 全 0） | N（無亮態，T 無法標定） | 否 | defer（R4） | unverified.md U3 |
| F7 | Y | Y（panel_secs） | N（無異常，無需預測） | 否 | accept | 2.3–5.5 s |
| O1-05（10-30 s1 account1 mail_receive 16:22:51–16:23:30） | 完成截圖 `162404_account1MRDone.png` 存在（NAS），本次未建立成因主張；Stuck 截圖不存在 | Y（主 log／Detail log 行） | N（無可寫的預測；本探針 6 試驗全無可領項目，無法重現） | 否 | defer（R4） | 見 dispositions.md §1.3 B3 |
| O1-07（10-30 s1 account2 mail_receive 16:28:45–16:42:50，35 tick，timeout->STATUS_EXIT） | Y（`164250_account2MRStuck.png`，NAS，1491184 B；已開檔：左視窗 account1 禮物盒空，右視窗 account2 為促銷包裹「橫向滑動來開封」畫面） | Y（NAS Detail L3775 `16:42:50_account2 mail_receive timeout -> STATUS_EXIT`、L3782 `ClaimAllMail fail`） | N（預測可寫，但需 `mail_receive_v2`＋R2 且信箱狀態現況不可重現，本計畫內未測） | 否 | defer（R4）；邊界案例 | dispositions.md §1.3 B1；已停手待協調者裁示 |
| O1-16（10-31 s1 account2 mail_receive 15:59:03–16:00:55，4 tick） | 完成截圖 `160128_account2MRDone.png` 存在，本次未建立成因主張 | Y | N | 否 | defer（R4） | 見 dispositions.md §1.3 B3 |

disposition＝fix 的列數：**0**（O1-17 為 daily_reward，不在 O5a 範圍）。→ O5a 的覆蓋集合為空：不寫程式；沒有 `mail_receive_v2`；PokeCard.py 無變更（diff＝0）；R2 不需要。O5a 依 Contract 以「covers 集合為空」判 GREEN；被 defer 的 finding（F1、F5、F6、O1-05、O1-07、O1-16）一律列入 `..\unverified.md`（不因此被視為已解決）。

## 3. 下一步診斷建議（對被 defer 的 finding）
見 `..\dispositions.md` §1（O1-05／07／16）與 §3（F1／F5／F6）。共同條件：需要「信箱首屏有可領項目」的當日，同時取得首屏截圖、handler log 行、以及一個可證偽的預測，三者齊備才能升級為 fix；升級後仍須先取得 R2（逐字許可）才可修改 PokeCard.py。

## 4. O5b
見 `runs_table.md`。
