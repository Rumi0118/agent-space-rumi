# NIKKE 長期專案建立 + 現況校對

**狀態**：已完成
**記錄日期**：2026-08-28~29

## 內容（原 `PROCESS_LOG.md` session 1 逐字保留）

**目標**：建立 NIKKE long term project；把既有認知跟實際狀況校對。

**做了什麼**

1. 讀 `llm-wiki/wiki/index.md` → `game-automation-system.md`、`pic-click-migration.md`
2. 讀 `Skill("game-sikulix-index")` v1.3.4，比對出 4 處架構數字與 wiki 衝突
3. 實地校對 `Nikke.py`（1308 行、57 函式、304 張圖、`reset_hour=4`）
4. 查 game-automation git `status` 與 `log`（Nikke.py 相關 6 個 commit）
5. 比對 08-20 ~ 08-28 的 Nikke log（本機 1 天 + NAS 8 天）
6. 查 `Win32_Process` 與 `RemoteRun_lock.txt` 確認行程與 semaphore 狀態
7. 依 `../gf2/` 相同結構建立本專案資料夾

**產出**

- 六個檔案的專案骨架（INDEX / requirements-raw / agent×2 / runtime×2）——**2026-09-17 已改採 `README.md`/`STATE.md`/`USER-PROMPT.md`/`items/` 樣式，見專案根目錄**
- 重生 Nikke.py CODE INDEX 57 筆（取代 wiki 的偏移行號），現存 `agent/PROJECT.md`
- 9 項 finding，原記於 `RESUME.md`，2026-09-17 起分散進 `items/*.md`

**使用者裁決**

- D 區 5 處文件衝突 → 一律以 wiki 為準，`game-sikulix-index` SKILL 標為架構數字過期
- C-1（`MissionSpe` 死開關）、C-2（`InfinitePassGetCheck` 未定義）→ 這輪不修，記進待辦（見 [[todo-missionspe-dead-switch]] / [[todo-infinitepassgetcheck-undefined]]）

**未完成 / 交棒（當時）**

- F4（25 張未追蹤 png，含現役活動圖無備份）未處理 → 見 [[done-untracked-images-f4]]
- F3 / F5 / F7 / F8 待使用者決定 → 各自獨立 item 檔案
- C-3（`.skl` 死檔）使用者未回覆，保留 open
- `Nikke.py` 2026-08-28 00:09 的改動來源未確認，未逐行比對 diff
- 本專案尚未 git commit（`workflow-backup` repo）——**已於後續 session 補上**
