# 12:33 換隊時 `GunChangeTeam2Leader.png` 比對分數 0（疑似造成第 2 梯隊失去隊長）

**狀態**：待辦（open）——**origin 是「推論」，不是已證實**
**發現日期**：2026-10-01

## 證據（Detail log，時間順序）

```
12:28:10 BackToTitle, Use Time: 5min 12sec
12:30:33 Change Team ChangeQuick           ← GFChangeQuick
12:31:33 Change Team
12:31:48 ChangeTeamPOS Click: 5            ← GFChangeTeamPOS(5)
12:32:00~12:32:38 Retire* 一串 WaitClickRandom（篩選槍種）
12:33:45 GetmatchScore: GunChangeTeam2Leader.png, Score: 0
12:33:46 ChangeInSpe not find: GunChangeTeam2Leader.png
12:34:18 Snapshot GFChange3Fail_1234        （檔案存在：0AutoLog\GirlsFrontlineGFChange3Fail_1234.png，本次未開）
… 13:15:25 Mission Start 52 → 彈窗「第2梯隊沒有分配隊長」
```

- `GFChangeInSpeGun`（`GirlsFrontlineChangeTeam.lua:96`）在找 `GunChangeTeam2Leader.png` 時 matchScore = 0（完全沒有相似區域，而不是 0.84 之類的「差一點」）。0 分通常代表**畫面不在預期狀態**（例如上一個 UI 動作還沒完成／畫面還在轉場／截圖時機太早），而非樣板圖過期，但**這是推測**。
- 從 12:33 到 13:15 之間，第 2 梯隊的隊長被誰/何時移除，沒有直接證據；「換隊失敗 → 隊長空缺」是**最合理的時序推論**，未驗證。

## 未做（要下結論前需要）

- 打開 `GirlsFrontlineGFChange3Fail_1234.png` 看 12:34 當下畫面。
- 讀 `GFChangeInSpeGun`／`GFChange3` 全文，確認換隊流程在 Spe 槍失敗後是否會留下「隊長已退出、新隊長未補上」的中間態。
- 檢查同類的 `ChangeInSpe not find` 在過去幾天出現次數與間隔（是偶發還是常態）。
- 與負載對時：見 [todo-claude-desktop-load-sensitivity.md](todo-claude-desktop-load-sensitivity.md)。

**disposition**：open。

## 待使用者決定

- 要先看 12:34 截圖與換隊程式碼嗎？

## 補充：截圖已看（2026-10-01 晚，證據已封存）

證據：[runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/](../runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/MANIFEST.md)

- `screenshots/1233_...GunChangeTeam2Leader.png_fail.png`：選角清單**已完整渲染**，無載入中／轉場跡象；清單可視範圍內沒有目標槍卡；底部已選 4 人、第 5 格空。→ 這次比對失敗**不像渲染延遲**，更像「目標卡不在可視範圍」（需要捲動？或已被別隊占用？**未驗證**）。
- `screenshots/1234_GFChange3Fail.png`：「梯隊編成」**梯隊 1 少 1 人（第 5 格空）**；梯隊 2 的隊長狀態在這張看不到。
- 因此：「換隊失敗 → 梯隊 2 失去隊長」的**時序推論仍成立，但中間機制（為何目標卡不在可視範圍、梯隊 1 為何少 1 人）未查**。
- 仍未讀：`GFChangeInSpeGun`／`GFChange3` 全文；未看 `1248_ChangeQuickBackError.png`。

## 後續觀察（2026-10-02 例行 log review）

- 10-02 全日 Detail `not find`＝**0 筆**（10-01 Detail 為 1 筆，即 12:33 那次）。`ChangeInSpe: GunChangeTeam2Leader.png` 在 10-02 07:48／08:13／08:28／08:42／09:01／09:20 都**正常執行（無 not find）**。→ 12:33 的 `not find` 在兩天內是**孤立事件**，不是常態失敗。
- **但同一條失敗鏈在 10-02 01:11~01:45 又出現一次，這次自行恢復**：`Change Team ChangeQuick`(01:11) → `ChangeInSpe: GunChangeTeam10Leader.png`(01:12:58) → `Snapshot Alert GFChange3Fail_0113` → `Change Team Reset` → `ChangeQuickBackError`(01:22) → `GFMissionLongClickFail` 連發 13 次（01:23:53~01:42:58，每 ~1.6 分鐘）→ `GFMissionTeamInTimeout`／`TeamInStartfail_0145`(01:45)。之後 `Mission 81n, Use Time: 36min 4sec` 完成，`AutoMissionGo` 02:40 結束，**沒有進入 GFTitle 無限循環**（當天 ExitGame 僅 00:14、04:31、04:42…）。
- 這一次沒有 `not find`，但出現同樣的前兆組合（`GFChange3Fail`＋`LongClickFail` 連發＋`TeamInStartfail`）。**為何這次沒留下缺隊長狀態、10-01 那次卻有——未查**（0113／0145 截圖在 `Detail\`，**未開啟檢視、未封存**）。

## 更正與後續（2026-10-03）

- 「`not find` 在兩天內是孤立事件」成立，但**換隊失敗鏈本身會重複**，且 10-03 00:16 又發生；跨事件對照改在 [todo-change3fail-chain-precedes-leader-empty.md](todo-change3fail-chain-precedes-leader-empty.md) 追蹤。

## 補充（2026-10-04 晚）

- 使用者說明「梯隊 10 僅剩 Zas M21 是預期結果」後，已重讀 `GFChange3`：`GFChange3Fail` 只代表「選中的隊有空格→進 Reset」。10-01 12:34 那張（梯隊 1 有 4 人、第 5 格空）屬 **Mission 52 路徑**（`RetireATT.png`），與 81n 的 Zas 路徑不同；12:33 的 `GunChangeTeam2Leader` 比對 0 分仍是**這次**特有的異常（兩天內唯一一次 `not find`）。細節與統計見 [todo-change3fail-chain-precedes-leader-empty.md](todo-change3fail-chain-precedes-leader-empty.md) 末段。


## 2026-12-06 `/game-fix --all GF` 盤點結案。證據（全 log 09-30~12-06 逐日計數）：`ChangeTeamPOSClickError`／`ChangeQuickError` 最後出現 10-21；`GunChangeTeam2Leader` 最後出現 10-19；之後 46 天以上為 0。換隊失敗的剩餘症狀（`GFChange3Fail`，最近 12-03）由 todo-change3fail-chain-precedes-leader-empty 追蹤。
