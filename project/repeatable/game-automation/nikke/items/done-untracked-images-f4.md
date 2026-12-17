# F4 — git work-tree 未 commit 變更（含現役活動圖無備份）

**狀態**：已結案（2026-11-09：備份已涵蓋；遊戲 repo 已無 .git）
**發現日期**：2026-08-29

## 內容（原 `RESUME.md` F4 逐字保留）

git work-tree：`Nikke.sikuli` 內 **25 張 png 未追蹤**、3 張已刪未 stage、`Nikke.py` / `Nikke.html` modified 未 commit。未追蹤的包含**現役限時活動圖**（`1786782558602` / `1786782585938` / `1787846804203` / `MissionSpeMissionEnter` / `MissionSpeMissionRepeat` 全部 untracked）→ 這些圖只存在本機，**沒有任何備份**。

**disposition**：open（下一步 #1，優先度最高）

## 附帶疑點

- `Nikke.py` mtime 為 2026-08-28 00:09，晚於最後一次相關 commit（`df35731`）。使用者未說明是誰改的，內容差異未逐行比對——處理本項時一併確認。

## 待使用者決定

- 25 張未追蹤 png（含現役活動圖）要 commit 還是還原？

## 裁示結果（2026-11-09）
- 背景：2026-10-23 起遊戲 repo 已無 `.git`（見 AGENT 規則 9），本 item 的「git 未追蹤」前提已不成立；現行備份＝known-good 快照（今天的在 `D:\GameKnownGood\Nikke\`）。
- 使用者回答（原話）：「依照新版 /game-fix 處理問題的邏輯來比照處理」。尚未結案；按 /game-fix 邏輯，下一步＝確認 known-good 快照是否涵蓋這 25 張現役圖，再判斷是否可結案。

## 處理結果（2026-11-09，依新版 /game-fix 邏輯）
- 本項是「備份有沒有涵蓋」的問題，不是「清掉哪些」：25 張圖是現役圖，不屬規則 9 的封存範圍，不搬。
- 核對：`D:\GameKnownGood\Nikke\2026-11-08_2321\Nikke.sikuli\` 有 342 張 png（含整個資料夾與 libs），原 item 點名的 5 張現役活動圖（1786782558602、1786782585938、1787846804203、MissionSpeMissionEnter、MissionSpeMissionRepeat）都在。
- 快照之後新增 4 張（1793000000013～16.png）尚未入快照；下一次 /game-fix 步驟 0 的快照會涵蓋。
- 「Nikke.py 附帶疑點」：遊戲 repo 已無 .git，無從比對，不再追。
- 狀態：結案（備份已涵蓋）。
