# 開著 Claude desktop 時負載升高，腳本超出時間容忍範圍而卡住（使用者陳述）

**狀態**：待辦（open）——**因果關係尚未被證據證實**，目前只有「負載偏高」的實測，沒有「負載導致失敗」的對時證據
**發現日期**：2026-10-01

## 使用者陳述（原文見 `USER-PROMPT.md` 2026-10-01）

開著 Claude desktop → 電腦負荷變大 → 效能下降 → 超過運作彈性範圍 → 幾乎跑不了 → 卡在非預期的迴圈。

## 實測（2026-10-01 約 19:50，同一時間點快照）

| 項目 | 數值 |
|---|---|
| CPU | i5-4460（4 核 4 執行緒，2014 年 Haswell） |
| RAM | 總 15.9 GB，**空閒僅 1.8 GB**（約 89% 使用） |
| `NoxVMHandle`（夜神 VM） | 工作集 873 MB；**6 秒內吃 14.0 CPU-秒 ≈ 2.3 核 ≈ 總 CPU 的 58%**（腳本當下正在跑） |
| `claude`（desktop） | **14 個行程，合計約 1.75 GB**；6 秒內合計約 1.7 CPU-秒（約 0.3 核） |
| `claude-allow-click.exe` | 2 個行程，自 09-21 起累計 CPU 約 207,003 秒；6 秒內 1.59 CPU-秒（約 0.27 核，**持續佔用**）——用途與是否必要未查 |
| 行程優先權 | Nox 與 claude 皆 Normal（無差別）；電源計畫「平衡」 |

結論僅限：Nox 單獨就吃掉過半 CPU，RAM 餘裕很小，Claude desktop 再加 1.75 GB／約 0.3 核會進一步擠壓——**負載偏高屬實**。

## 不能下的結論（證據不足）

- Claude desktop 於 **19:05 重啟**（所有 claude 行程 StartTime 19:05~19:06），之前的啟動／關閉歷史無從追溯，**無法把過去任何一次卡住跟 Claude desktop 是否在開對時**。
- 目前 log 中最長的一次卡死（13:15 起至今）是**遊戲內彈窗**造成，見 [done-team2-leader-dialog-stuck-since-1315.md](done-team2-leader-dialog-stuck-since-1315.md)——這次**不是負載造成**（Claude 19:05 才重啟，但卡住從 13:15 就開始，且畫面證據是確定性彈窗）。
- 負載是否是**觸發源頭**（例如 12:33 `GunChangeTeam2Leader.png` 比對分數 0 是否因 UI 還沒渲染完），**未驗證**，見 [done-gunchangeteam2leader-not-found-1233.md](done-gunchangeteam2leader-not-found-1233.md)。

## 結構上「對負載敏感」的程式碼線索（只是候選，未量測）

- `GFTitle()` 的出口判斷是 `exists("CombatIcon.png", 0)`——**逾時 0 秒＝只比對一次**；`GFCancelSet`／`ExistClickRandom(m,0)` 等同。若 Nox 渲染延遲，一次比對沒看到就判定不存在。
- 大量固定 `wait(3)`／`wait(5)`，沒有依機器忙碌度調整。
- `Settings:set("MinSimilarity", 0.85)` 固定。

## 要證明「負載→失敗」需要的證據（未做）

1. 持續記錄（例如每 30 秒）Nox／claude／總 CPU 與可用 RAM 到檔案，之後可與 log 失敗時間對時。
2. 同一個失敗型態（例如 `Not find`／`GFTitle Round` 異常增加）在「Claude desktop 開」與「關」兩種條件下的發生率比較。
3. 或直接在負載高時，驗證 `exists(..., 0)` 單次比對的漏判率。

## 待使用者決定

- 要先做證據蒐集（上面 1），還是直接採緩解？
- 可能的緩解方向（都**未實施**，且部分是系統層設定，需你同意）：腳本跑時關閉／縮小 Claude desktop；把 Nox 行程優先權調高；降低 Nox 解析度／FPS；把關鍵的 `exists(x,0)` 改成短等待；查 `claude-allow-click.exe` 是否能停。
- 提醒：我（Claude）本身就跑在 Claude desktop 裡，工作時這個負載無法同時關掉。

## 補充（2026-10-01 晚）

- 12:33 起因事件的失敗截圖顯示畫面**已完整渲染**（見 [runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/MANIFEST.md](../runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/MANIFEST.md)），單看這張，**不支持「渲染延遲導致比對失敗」**；這只是單一事件，不能推廣到其他時間點。
- 機器負載快照已存：`runtime/evidence/2026-10-01-team-leader-missing-gftitle-loop/logs/machine-load-snapshot_2026-10-01_1950.txt`。
- 仍缺：持續性的負載紀錄，才能與失敗時間對時。

## 補充（2026-10-04 09:58 即時量測）——目前最接近「負載→失敗」的線索，**仍是相關性**

| 項目 | 10-01 19:50 | 10-04 09:58 |
|---|---|---|
| 可用 RAM（總 15.9 GB） | 1.8 GB | **0.5 GB** |
| `NoxVMHandle` 工作集 | 873 MB | **66 MB** |
| `NoxVMHandle` 6 秒 CPU | 14.02 | 3.28 |
| Claude desktop 行程數 | 14（~1.75 GB） | 16~17（總記憶體本次**未量**） |

- 同時刻 Nox 畫面全白、腳本空轉 15 小時，見 [todo-nox-white-screen-exitgamefail-since-1003-1855.md](todo-nox-white-screen-exitgamefail-since-1003-1855.md)。
- **沒有的**：白屏發生時刻（10-03 18:55）的記憶體量測——Claude desktop 當時是否開著、佔多少，都無紀錄。所以仍不能說「Claude desktop 造成白屏」。
- 最便宜的驗證：之後每隔幾十秒記錄可用 RAM、Nox 工作集、Claude 行程總記憶體到檔案；再等下一次白屏／卡死時對時。

## 補充（2026-10-04 13:52）——重啟 Nox 後的對照與 Nox VM 配置

- 白屏已隨 Nox 在 11:33 重啟而結束（見 [todo-nox-white-screen-exitgamefail-since-1003-1855.md](todo-nox-white-screen-exitgamefail-since-1003-1855.md)「恢復經過」）。重啟後 `NoxVMHandle` 工作集 754 MB、可用 RAM 1.24 GB。
- **Nox VM 配置 8,064 MB（宿主 15.9 GB 的一半）**；Claude desktop 16 行程私有記憶體 3,213 MB——這兩項是宿主上最大的兩塊。
- 10-03 18:55 白屏起點時 Claude desktop 至少有 1 個行程在跑（最早行程 10-02 06:17 起），**但當時的行程數／記憶體沒有紀錄**。
- 仍缺：白屏當下的連續量測。建議做法見使用者問「怎麼辦」後的回覆（持續記錄＋卡死偵測），尚未實施。

## 補充（2026-10-04 16:52）——**反例：可用 RAM 很低但腳本正常**

- 16:52 量測：可用 RAM **0.60 GB**（白屏時 0.5 GB）、`NoxVMHandle` 工作集 922 MB／Private 2,252 MB、claude 16 行程私有記憶體 3,136 MB；**同時腳本健康**（Mission 52 連續完成、`ExitGameFail` 0 次、Runtime Error 0）。
- 因此「可用 RAM 只剩約 0.5 GB」**單獨不能解釋白屏**（它在正常運作時也成立）。白屏時唯一明顯不同的量測是 **Nox VM 工作集 66 MB**（正常 750~920 MB），但仍不知道是原因還是結果。
- `BackToTitle` 耗時對照（log 事實，n 小）：10-03 白屏前平均 132 秒（n=38，最大 332 秒）；10-04 Nox 重啟後平均 192 秒（n=18，最大 347 秒）。**同一量級，不能據此說「重啟後變慢」**；`GFTitle` 每輪本來就約 17~30 秒，返回主畫面約需 8 輪≈4 分鐘。

## 補充（2026-10-06 10:53 量測，腳本正常運作中）——**削弱**「Nox 工作集小＝白屏」的線索

| 項目 | 10-01 19:50 | 10-04 09:58（白屏） | 10-04 13:52 | 10-04 16:52 | 10-06 10:53（正常） |
|---|---|---|---|---|---|
| 可用 RAM（15.9 GB） | 1.8 GB | 0.5 GB | 1.24 GB | 0.60 GB | **0.65 GB** |
| `NoxVMHandle` 工作集 | 873 MB | **66 MB** | 754 MB | 922 MB | **128 MB** |
| `NoxVMHandle` Private | — | — | 1,911 MB | 2,252 MB | **3,775 MB** |

- **工作集 128 MB 時腳本是正常的**（主 log 10:51 仍在寫、無白屏）→ 「工作集小是白屏的訊號」**不成立**，先前我強調的這條線索作廢。可用 RAM 0.5~0.65 GB 也已多次在正常時出現。
- **新趨勢（相關性）**：`NoxVMHandle` 私有記憶體由 10-04 13:52 的 1.9 GB 漲到 10-06 的 3.8 GB（約 +1.9 GB／45 小時，Nox 於 10-04 11:33 重啟後沒再重啟）。原因未知；是否與 10-03 18:55 白屏前的狀態相似，**無該時點的量測**。
- Claude desktop 17 行程、Private 3,111 MB；最早行程 StartTime 10-06 10:49（desktop 剛重啟）。

## 補充（2026-12-08 量測）與建議做法

- 使用者 12-08：「本地端已經 LOADING 夠重了不要再調高了」（回答閃退實測是否加核心數時）。
- 量測：宿主可用 RAM 2.1 GB；私有記憶體 claude 14 行程 3.84 GB、`NoxVMHandle` 1.9 GB。Nox VM 配 8,064 MB，模擬器內 `MemAvailable` 5.6 GB（實際用約 2.4 GB）。
- CPU（6 秒取樣）：`NoxVMHandle` 9.7 秒；`claude-allow-click.exe`（桌面 `claude-tools`）1.6 秒（約 0.27 核，持續）。

建議做法：在閃退實測（`todo-game-crash-and-black-screen-20261208.md`「建議做法」）多一項要試的設定：降低 Nox 記憶體；數值問使用者。

- 2026-12-08 simply-1 no：步驟重複、4,096 無出處、「沒有變差就留下」無出處 → 同日已併入閃退 item、數值改問使用者、刪除該門檻。

- 2026-12-08 使用者裁示（AskUserQuestion）：「降到 4 GB 試 (建議)」。
