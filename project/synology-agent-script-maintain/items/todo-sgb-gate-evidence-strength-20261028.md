---
status: todo
original_date: 2026-10-28
source: [[done-sgb-publish-contract-spec-20261020]] /project-run /gate-qa 第 3 輪備註與 QA 報告 F2–F12（2026-10-28 收尾）
---

# synology-git-backend gate 證據強度補強（AC19／AC20／AC24、F3、歷史答案文字）

從 [[done-sgb-publish-contract-spec-20261020]] 收尾拆出（不影響該 item 的 DONE 判定）：

- F3：真實發布紀錄裡的 `nas-rev-sync` 輸出是失敗樣貌（已標註），補一份通過樣貌並放在同處。
- AC19：「恰一筆真實發布」取決於把其他發布歸為 bookkeeping，Contract 需明確定義。
- AC20：NAS 證據只涵蓋 b8 窗口，b8 `untouched-before` 雜湊清單遺失；b8 拋棄式 repo 清理為假設、未比對。
- AC24：字面（「735bed8 早於任何目標檔 commit」）不成立，改為以最後 Contract commit 判斷。
- 歷史被取代的答案文字（原 item L2462、L2575）加明確「已取代」標記或移到附錄。
- sgb-2..9 fresh 答案停在 b9，b11／b12 後重問。
