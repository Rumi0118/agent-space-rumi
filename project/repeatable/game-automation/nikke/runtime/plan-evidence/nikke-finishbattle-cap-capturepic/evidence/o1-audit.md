# O1 audit（編輯前盤點，2026-10-08）

原始枚舉輸出：`o1-enumerations.txt`（grep／函式體全文／common.py 全文／檔名計算／來源檔指紋）、`o1-d3.txt`、`baseline-g4.txt`（G4 基線）。

## (a) `FinishBattle(` 12 處（實測 COUNT=12，與 scope 相符）
| 行 | 分類 |
|---|---|
| 669 | 有效呼叫（PVProokie 區） |
| 711 | **def** |
| 755 | 有效呼叫（`TribeTower()`，`if (not FinishBattle(...))`） |
| 756 | 有效呼叫（`TribeTower()`，755 為 falsy 時再呼叫） |
| 766、776、781 | 有效呼叫（SimulationRoom 系列） |
| 834 | 有效呼叫 |
| 915 | **被註解掉** |
| 916、917、918 | 有效呼叫 |

= 1 def + 10 有效 + 1 被註解 = 12。另 `grep FinishBattle`（不含括號）多 1 行：:717 `savelog(1,'FinishBattle','WhileForceBreak')`，是字串而非呼叫。

函式體全文（`o1-enumerations.txt` (a3)）：
- `if tmp>100:` 分支（:716-718）原本只有 `savelog(1,'FinishBattle','WhileForceBreak')` 與 `break` 兩行。
- `break` 離開 `while` 後函式到 :733 結束，**沒有 `return`**，因此上限分支的回傳值是 `None`。
- 其他離開路徑：`return False`（:721-723，sleep 5）、`return True`（:724-726、:727-729，sleep 14）、`break`（:730-731、:732-733，亦回傳 `None`）。
- 新增兩行（註解＋`common.CapturePic(...)`）插在 `if tmp>100:` 與 `savelog` 之間，只在該分支執行；不改上限值、`savelog`、`break`、回傳值。`CapturePic` 自身有 `try/except Exception`，不外拋 Python 例外。
- 程式碼事實（僅記錄，不推論為成因）：`TribeTower()` :755-756 `if (not FinishBattle(...)): FinishBattle(...)`，回傳 `False` 或 `None` 都會讓呼叫端再呼叫一次。

## (b) `CapturePic(` 9 處（實測 Nikke.py=6、common.py=3，與 scope 相符）
- Nikke.py：:154、:387、:399、:628、:698 為有效呼叫（5）；:1105 被註解（1）。
- libs/common.py：:199 `def CapturePic(item)`；:354、:402 為 `pic_click` 失敗路徑的呼叫。
- 簽名 `CapturePic(item)`；保護範圍：整段在 `try/except Exception` 內（:200-217），Python 層 `Exception` 被攔住並 `savelog(1,"CapturePic","CapturePic Error: ...")`。Java 層例外是否被此 `except Exception` 攔住沒有證據（Jython 下 `java.lang.Exception` 通常也會被攔，但本任務沒有實測），列 R1 accept。
- 同型先例：:628 `FriendSendGift` 的 `WhileForceBreak` 分支內同樣先 `savelog` 再 `common.CapturePic(...)`；:154 為上一輪 `b8f9548`。

## (c) `sikulix-maintain-checklist.md` 11 組
| 組 | 適用 | 一句理由 |
|---|---|---|
| 1 註解紀律 | 適用 | 新增行含一行指標註解（`# plans/<name>（日期）：摘要`），並在 `agent/PROJECT.md` §9 補一列（O4a） |
| 2 detect_stage check-fallback | 不適用 | 不涉及 FLOW 步驟或 `detect_stage()` |
| 3 精準度優先於延長 timeout | 不適用 | 不是修圖片點擊失敗，也不改任何 timeout／上限值 |
| 4 `method="find"` vs 裸 exists | 不適用 | 不新增檢查點；`CapturePic` 非 `pic_click` |
| 5 多症狀分開記錄 | 適用 | 只記錄 `FinishBattle` 上限這一個症狀；`:755-756` 僅作程式碼事實，不編因果 |
| 6 HEAD 快照隔離 | 適用 | `Nikke.py` 工作區有 2 處使用者 WIP，O3 用快照隔離 commit |
| 7 使用者範例先找真實出處 | 不適用 | 使用者沒給程式碼範例；新增行直接取自 codebase 真實先例 :154／:628 |
| 8 簡化寫法≠減少 state | 不適用 | 無 FLOW 重寫 |
| 9 Pattern 1 成功後單次確認閘 | 不適用 | 無 `handle_XXX()`／`BackTitle()` 確認閘；本任務僅 Nikke 的單一迴圈上限 |
| 10 跨帳號長呼叫佔主迴圈 | 不適用 | Nikke 單帳號，非多帳號 PokeCard 排程 |
| 11 Pattern 2 `method="find"` 誤套 | 不適用 | 無 click 鏈式寫法改動 |

## (d) 共用檔案與跨 session（3 項）
- (d1) 已在動手前 `Skill("game-sikulix-index")`（本次 session 執行階段第一個動作，2026-10-08）。
- (d2) 本 session 沒有 `ListAgents` 工具；依 Contract fallback 改用 `mcp__ccd_session_mgmt__list_sessions`（limit 15）。其他 session：`Pokecard 遊戲自動化確認`（12:23Z，非執行中）、`Ankulua-gf 專案新增`（12:20Z）、`GF2 日誌失敗記錄`（12:16Z），其餘為 10-07 以前的無關 session；皆 `isRunning=false`。本任務只改 `Nikke.py`、不碰 `libs/common.py`／`game-scheduler.ps1`，§A 無需通知。
- (d3) `o1-d3.txt`：`libs/common.py` 乾淨（`git status --short` 無輸出）；`game-scheduler/game-scheduler.ps1` 為 ` M`（他人未 commit 修改）。本任務不碰兩者。

## (e) `Nikke.py` 未 commit 修改（`baseline-g4.txt`）
`git diff -U0 -- Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py` 共 **2 個 hunk**：:36 `MissionSpeEndDate`（`2026,10,1`→`2026,10,8`）、:42 `MissionSpeMissionRepeat`（`1790416638956.png/0.80`→`1790941405289.png/0.90`）。

`git status --short -- .../Nikke.sikuli/`（全文見 `baseline-g4.txt`）：`Nikke.html` ` M`、3 個 png ` D`、`Nikke.py` ` M`、多個未追蹤 png。

## (f) 檔名長度
`HHMMSS_FinishBattleCap`＝6＋1＋15＝**22**；`CapturePic` 逐步：`item.split("_",1)` → prefix=`HHMMSS`、rest=`FinishBattleCap`；`os.path.basename(rest)`＝`FinishBattleCap`（無路徑字元，不變）；`item[0:22]` 取前 22 字元＝整個 item，不截斷（恰在邊界，R3）。

## (g) 事證來源檔
`Ankulua\0AutoLog\Detail\230805_BackTitleBreak.png`：存在；2236991 bytes；mtime 2026-10-07 23:08:06.866；sha256 `daf70b819f1a14e1da3582e2ec367ab1d09822d55e3f927a164235c5a9766542`（與 Contract 起草值相同）。

## checked
(a)12 ＋ (b)9 ＋ (c)11 ＋ (d)3 ＋ (e)2 ＋ (f)1 ＋ (g)1 ＝ **39**。實際計數與 scope 全部相符，無差異。

## Findings
| id | 位置 | 問題 | disposition |
|---|---|---|---|
| F1 | `Nikke.sikuli/Nikke.html`（已追蹤、` M`）、3 個 ` D` png、多個 `??` png | 皆為使用者／他人 WIP；`.html` 是 SikuliX IDE 鏡像，與 `.py` 本就不同步 | accept（不納入本 commit、不改動；G3 擋住） |
| F2 | `game-scheduler/game-scheduler.ps1` ` M` | 他人未 commit 修改 | accept（本任務不碰） |
| F3 | `CapturePic` | Java 層例外是否被攔住無證據（R1） | accept |
| F4 | `FinishBattle` 上限 `break` 後回傳 `None`；`TribeTower()` :755-756 會再呼叫一次 | 程式碼事實 | accept（僅記錄，不推論為 10-08 兩次上限的成因；根因判斷 out-of-scope） |
| F5 | 檔名 22 字元恰在 `item[0:22]` 邊界（R3） | 日後改名須重算 | accept |
| F6 | 診斷只截「撞上限當下」一張，看不到 11 分鐘內的畫面變化 | 診斷限制 | accept（Contract 本就只要求補一次截圖） |
| F7 | game 倉多 session 共用、pokecard session 正並行 commit | 競態風險 | accept（以 G1–G5＋同一條指令＋commit 後 (0) 控制） |
| F8 | 本 session 無 `ListAgents` | 以 `list_sessions` 代替 | accept |

無 fix 類 finding；O2／O3／O4／O5 為 Contract 預設義務，不是 O1 新增的 outcome（Doctrine 8）。
