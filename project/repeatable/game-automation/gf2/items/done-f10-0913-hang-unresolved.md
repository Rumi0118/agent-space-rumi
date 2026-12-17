# F10 — 09-13 一輪卡死未正常結束（根因未查）

**狀態**：待辦（open）
**發現日期**：2026-09-17（發生於 2026-09-13）

## 內容（原 `RESUME.md` F10 逐字保留）

**一輪卡死未正常結束**：21:58:45 `GF2_Start`→`LivingRoom_Start`（21:58:45）→`EnterGame_StartGF2Launcher`（21:59:10）→`EnterGame_StartGame`（21:59:37）之後**完全靜默 ~54 分鐘**，無任何 log、無 `GF2_End`；直到 22:53:47 下一輪嘗試啟動時偵測到 semaphore 仍被佔用而等待，22:54:55 才「Semaphore released」拿到鎖繼續，22:54:56 開新一輪並於 23:46:50 正常 `GF2_End`。期間主 log 沒有 Exception/Traceback，`errors` 動作抓不到（不是文字層級錯誤，是流程卡死不動），是從 Start/End 配對比對才發現的結構性異常。

**disposition**：open——根因未查：疑似遠端連線／GF2 啟動器在 `StartGame` 之後卡住；當天靠下一輪排程自然接手，未造成整天空窗，但卡死原因不明，且卡死期間 semaphore 被佔用會擋住其他遊戲腳本的 CRD 操作。

## 同一輪 session 一併查出的關聯資訊

- 這是 2026-09-17 session 對 09-11~09-17 這幾天 log 做的一次系統性 fail 稽核所發現，同一輪也在 `../runtime/wait-click-fails.md` 新增 09-11~09-15 共 12 筆 `[pic_click][wait] Failed`（詳見該檔），並更正了 [[todo-f3-special-event-dates]]（`SpecialEndDate1` 誤判為過期，實際已被改到今天到期）。
- 真正 error（Exception/Traceback）與已知的 `RunCMD Fail:` 坑，這 7 天（09-11~09-17）皆為 0 筆。

## 待使用者決定

- 要不要現在排查 F10 根因？還是先觀察有沒有重現再說（目前只出現一次，且當天靠下一輪排程自行接手，沒有造成整天空窗）


## 裁示結果（2026-11-09）
- 使用者裁示：「標成『無再現，封存』（Recommended）」→ 不再主動查，若再發生重新開案。待裁示已裁示；狀態改為 closed（無再現，封存）。

## 狀態更新（2026-11-09）
依使用者裁示標為「無再現，封存」：近期 log 無再現，不再追蹤；若再發生再開新 item。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。

已搬至 `agent/AGENT.md` 硬性規則 11／12（2026-11-22 領域規則掃描）。
