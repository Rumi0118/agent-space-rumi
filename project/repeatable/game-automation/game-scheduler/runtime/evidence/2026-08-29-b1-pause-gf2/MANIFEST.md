# B1 證據封存 — 暫停排程後 GF2 仍被觸發

**事件**：2026-08-29 晚上九點過後，使用者已按「⏸ 暫停排程」，GF2 仍跳出來
**封存時間**：2026-08-29 23:32（session `claudecode-2e`）
**封存原因**：`push-log.ps1` 以 `/MOV /MINAGE:1` 搬檔，超過 1 天的 log 會被移到 NAS
`\192.168.14.14\OldData\00 Old Game Log\Record`，本機留不住
**狀態**：**僅封存，未做任何分析**。使用者指定之後再處理。

---

## 檔案清單

來源根目錄：`D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog\`
複製方式：`cp -p`（保留原始 mtime），未做任何內容修改。

| 檔案 | 大小 | 原始 mtime |
|---|---:|---|
| `game-scheduler_2026-08-29_Log.txt` | 65,818 | 2026-08-29 23:32 |
| `game-scheduler_2026-08-28_Log.txt` | 61,062 | 2026-08-28 23:57 |
| `GF2_2026-08-29_Log.txt` | 5,810 | 2026-08-29 18:07 |
| `GF2_2026-08-28_Log.txt` | 9,576 | 2026-08-29 00:49 |
| `Nikke_2026-08-29_Log.txt` | 20,376 | 2026-08-29 23:16 |
| `PokeCard_2026-08-29_Log.txt` | 392,310 | 2026-08-29 23:16 |
| `Ankulua_2026-08-29_Log.txt` | 8,575 | 2026-08-29 21:02 |
| `Bahamut_2026-08-29_Log.txt` | 655 | 2026-08-29 07:51 |
| `Detail/GF2_2026-08-29_Log.txt` | 114,602 | 2026-08-29 18:07 |
| `Detail/GF2_2026-08-28_Log.txt` | 276,423 | 2026-08-29 00:52 |
| `Detail/GF2_GF2Send_2026-08-29_Log.txt` | 4 | 2026-08-29 06:08 |
| `GF2-done-marker_D-GF2.txt` | 232 | 2026-08-04 04:32 |

`GF2-done-marker_D-GF2.txt` 的來源是 `D:\GF2.txt`（Nikke.bat / GF2.bat 的 `Done.` 標記檔），檔名加前綴避免與 log 混淆。

**注意**：`game-scheduler_2026-08-29_Log.txt` 複製當下 scheduler 仍在運作、檔案仍在成長
（23:27 時為 65,748 bytes，23:32 複製時為 65,818）。此份是 **23:32 的快照**，非當日完整檔。

---

## 刻意未複製

| 項目 | 理由 |
|---|---|
| `Detail/Nikke_2026-08-29_Log.txt`（226 KB）、`Detail/PokeCard_2026-08-29_Log.txt`（1.4 MB）、`Detail/Ankulua`、`Detail/Bahamut` | 屬遊戲內部流程細節，與「暫停是否生效」無直接關係。若之後判定需要，原檔可能已被搬到 NAS，需去 `Record\Detail\` 取 |
| `0AutoLog\Keep\` | 含敏感資訊，依既有規則不進 Git |

---

## 封存當下觀察到的檔案狀態（事實，未做推論）

1. `GF2_2026-08-29_Log.txt` 與 `Detail/GF2_2026-08-29_Log.txt` 的最後寫入時間都是 **18:07**，
   早於使用者回報的事件時間（21:00 之後）。
2. `Detail/` 內**不存在** `GF2_GF2_2026-08-29_Log.txt`（GF2 當日 finish semaphore）。
   ⚠️ **2026-08-29 事後更正**：此檔曾經存在——GF2 log 記載 `07:49:47_...GF2_GF2_2026-08-29_Log.txt created.`，
   於 `[21:02:15] GF2 evening reset: cleared done signal (local+NAS)` 被刪除。這是設計行為，不是異常。
   封存當下把它讀成「未建立」是錯的。
   （命名規則：finish sem 的 project 名重複兩次；`GF2_GF2Send_...` 是另一種檔案，不是 finish sem。）
3. `0AutoLog\` 內**找不到任何** `gs-watcher_*_Log.txt`。wiki 記載 gs-watcher 應寫在此處，
   實際不存在——gs-watcher 是否仍在運行，需另行確認。
4. `D:\GF2.txt` 最後寫入停在 **2026-08-04**，其後未再更新。

以上四點只記錄「檔案當時是什麼狀態」，**不代表任何結論**。分析時請照
`agent/PROJECT.md` §5 的排查順序（SKILL.md → bat → common.py → log），不要從 log 先下判斷。
