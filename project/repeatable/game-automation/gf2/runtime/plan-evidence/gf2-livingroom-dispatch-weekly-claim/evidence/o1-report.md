# O1 離線盤點報告（gf2-livingroom-dispatch-weekly-claim）

日期：2026-10-09。全程離線（PowerShell / 自寫 NCC 工具 / 7-Zip `l`、`x`），未啟動任何含 GF2.sikuli / GF2.bat / GF2.py 的程序，未動 GF2.py、common.py。

## (1) 出現處與呼叫者
- GF2.py dispatch 區塊 229–242：230 header 預檢、232 `EnterRewardPage()`、233 `pic_click(1764308797771 + targetOffset(141,266), wait)`、234 `exists(1764309017387, 5)`、235 (357,52) 點擊、236–238 else（log + `_DispatchGuardFalse` 存證）、239 無條件 `pic_click(1764694778770, exist, delay=3)`、240 `GetRewardClick()`、241 `BackTitle()`。
- 189（`EnterOperationsRoomPage`）0 個呼叫者，維持不動；206（弱對照）維持不動。
- 每日訂單的領取不在這裡：`GetReward()` ~618–625 有獨立領取（`GetRewardDaily Complete`）。故 else 分支不再做 239 的順帶 領取 點擊（O2 後），不影響每日訂單領取。

## (2) 普查
- 守衛上線前（09-28/29，來自 NAS 2607-09.exe 以 7z 讀取，見 `o1-2-7z-listing-2607-09.txt`、`o1-2-prepuard-raw-0928-0929.txt`）：5 個錨點。找到 2 次（09-28 06:38:24、07:48:45，各 +3s）；10s 失敗 3 次（09-28 23:02:39、09-29 06:51:12、09-29 21:12:47）。
- 上線後（09-30～10-09，`o1-2-census-postdeploy.txt`）：18 個錨點，17 個 guard=false（舊尾），1 個 unknown，0 個 guard=true，0 個新尾。另記錄 09-30 12:13:23 的 log 缺口。
- 時間線：最後成功 09-28 07:48:45；自 09-28 23:02:39 起 20 次失敗、1 次 unknown（09-30 12:13:23 log 缺口）、0 次成功。使用者 10-09 截圖 25/25 且 5/10/15/25 皆可領。

## (3) 206 逐次點擊（`o1-3-206-census.txt`、`o1-3-206-per-click.txt`）
- 19 次點擊（09-28～10-09），11 次後接 `1753837787588` Found。失敗 8 次為兩組各 4 連點（09-28 06:32–35、10-02 06:04–07）。
- 混淆：失敗可能是「無按鈕可領」而非「進頁失誤」，不能直接當作 offset 失效的證據。

## (4) 4 幀幾何（`o1-4-geometry-4frames.txt`）
- 主機 1920×1080，4 幀（3 張守衛前失敗截圖＋1 張）版面一致。調度室 header（79×44）於 (112,423) 命中，score≈0.9988，中心 (151,445)。
- 現行落點 (141,266) → (292,711)，落在 前往 按鈕（x122..421, y670..710）下緣反鋸齒列（y711 已出界 1px）。候選 Y=245 → 落點 y=690，上下各 20px 餘裕；X=141 保留。
- 按鈕右上角有紅色「!」徽章。
- Hd（狀態／造訪差異）：4 幀皆為失敗幀，沒有成功幀，只能確認版面不變，無法進一步檢驗。

## (5) 縮放與圖示偏移（`o1-5a`、`o1-5b`、`o1-5c`、`crop-milestones.png`）
- 標題樣板 1764309017387（138×23）於使用者截圖（2560×1600 原生）最佳縮放 1.78（246×41），原生 (97,1149)，score 0.94247，唯一。標題中心 原生 (220,1169.5)。
- S1：header 樣板在派遣頁標題區不命中（`o1-5b`）。
- 圖示（白色 bbox y 1211–1302，中點 1256.5；x 中點 276/468/660/852；半徑≈46 原生≈26 主機）。原生 dx 56/248/440/632、dy 87；主機 **DX=31,139,247,355、dy=49**。
- 現行 (357,52) 落在 25 號圖示中心右 3.5px、下 5.6px，仍命中圖示 25。
- 前提（未證實）：UI 以 1.78 均勻縮放（標題寬高比 246/138 與 41/23 一致）跨 16:10 原生截圖與 16:9 主機擷取。容差：圖示半徑≈26px，換算誤差預期 <6px。
- 注意：Contract 範例碼 dy 為 52，實測為 49，O2 採實測 49。

## (6) 語意
- `pic_click` wait：成功回 Match（點擊後 `sleep(delay)`，預設 0.5；含 offset 以 `"T:" in str(pic)` 判斷），FindFailed 記 `[pic_click][wait][time] Failed` 並 `CapturePic`，回 None。exist：找到點擊並回 Match，未找到等 `sec`，不存證。
- `CapturePic` 保留 `HHMMSS_` 前綴並截成 22 字，`DispatchGuardFalse` 變 `…DispatchGuardFa`。
- `GetRewardClick`（105–109）= exist(`1753837175128`, 14, delay=3) 加三個 exist(sec=0)。
- 遊戲內「5/10/15/25 里程碑」領取機制與已領圖示樣貌：未知，須待 O3 的 `_DispatchPageIn`/`_DispatchClaimed` 截圖。

## (7) 假說帳本（皆無直接證據；2 次重試僅是確認閘門）
- Ha（按鈕下緣 1px）：弱化為單一原因（同 offset 在 206 成功 11 次），未排除。
- Hb（點擊被吞，如剛關彈窗）：合理。
- Hc（轉場慢）：強烈弱化（成功約 3s，失敗在 +10s 仍為大廳）。
- Hd（狀態／造訪差異）：加強但未證實。
- 開放問題：233 自 09-28 23:02 起 20 次失敗（0 次成功），而 206 仍成功，無直接證據解釋（He 為時間相關性線索，見下）。
- **He（時間相關性，非因果證據；QA 第 3 輪 D7 補入）**：守衛前 5 錨點「Get dispatch revenue reawrd」→ 233 進頁點擊的間隔（原始時間見 `o1-2-prepuard-raw-0928-0929.txt`）：成功 2 次＝06:35:56→06:38:21、07:46:16→07:48:42（各約 2 分 25 秒）；失敗 3 次＝23:02:28→23:02:29、09-29 06:50:59→06:51:01、21:12:35→21:12:37（1–2 秒）；守衛後 18 錨點間隔同為 1–2 秒。game repo commit `db5c140`（2026-09-28 18:31:51，plans/gf2-livingroom-redundant-backtitle-removal）把 230 行無條件 `BackTitle()` 改成 `if not exists(header,0): BackTitle()`，同 commit 另移除 239 行一個緊接的 `BackTitle()`；兩次成功都在它之前，之後 20 次失敗＋0 次成功。時段不是解釋（失敗含 09-29 06:50 的早上輪）。commit 時間 09-28 18:31:51 不等於同步到執行機的時間，只能確定部署落在 07:48 成功與 23:02 首次失敗之間。限度：n=2 成功、同 commit 兩處改動（230 與 239）無法拆開、沒有成功幀可看當時畫面；這只是「事件前後」的時間相關性，不是因果。含義：若成因是「少了一次 BackTitle 的頁面／彈窗狀態重置」（Hb／Hd 的一種），則 Y=245＋2 次重試（第 2 次只多等 ≥15s，不做 BackTitle）可能兩次都失敗；本案不改修法（Contract 已核准、範圍內不還原 BackTitle），改以 O3 預案處理（見下）。
- **O3 判讀預案**：① 實跑 Detail 有 `…DispatchGuardFa`（兩次皆失敗）→ 優先假說為 He，下一步另案做「還原無條件 BackTitle」的 A/B（需新 Contract／使用者裁示，不在本案 targets）；② 有 `_DispatchPageIn`：以該輪 `[pic_click][wait] Found … T: 141,245` 出現 1 次或 2 次區分「第 1 次就進頁」與「重試才進頁」，兩者都不能單獨證明成因（Y 與重試同時改）；③ 缺 `_DispatchPageIn`／`_DispatchClaimed` 或 PageIn 已無「!」→ 未能判定。

## (8) 時間矩陣（ε≤0.5s 為假設，未實測）
- 里程碑單格 M_min≈7–9.5s、M_max≈26.5s。
- A 31–114s、B 38–121s、C ≈13s（無可領）、D 37–120s、E ≈12.5s、F 14–99s、G 落在 A 範圍、H 31–114s。
- 相對現況最壞增加 ≈ +81s／輪。排程器無單輪逾時（`$IntervalMin=5`，凍結警告 3 tick 後，僅手動 Stop）；GF2.py 區塊外無 timeout。→ 無外層逾時被超過。
- S3 預期等待：重試最壞多 10s（2×10s header）＋5s guard 間隔，已含上述範圍。

## (9) 寫入視窗與 WIP
- 目標區塊 229–242 與使用者 WIP 的 238 行（`_DispatchGuardFalse` CapturePic 存證，未 commit）重疊。WIP 其餘（Market、`<=`、Special 日期）在別處。
- 事前 sha256：GF2.py `019539A0…A2E9`；common.py `FD26317E…0FEC`。事前副本 `GF2.py.pre-edit.txt`；WIP vs HEAD diff 在 `gf2py-wip-diff-vs-HEAD.txt`。
- 現在（2026-10-09 O2 前）重算：兩者 sha256 與事前一致，GF2.py 未被他人改動。
- 倉庫：`--git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=<DROPBOX-ROOT>/Game`，`core.autocrlf=true`（diff 用 `--strip-trailing-cr`）。

## (10) 程序（P1）
- 事前：java 19200、1988、20900、14088；cmd 20196（PokeCard.bat）、4352（Ankulua.bat）。
- 事後（本報告撰寫時）：同上，另有 cmd 11448（Claude chrome-native-host）、21284（Chrome Remote Desktop）、14852（本工具 shell）；以完整 CommandLine 比對 `GF2\.sikuli|GF2\.bat|GF2\.py` → **0 筆**。O2 動手前仍需在同一指令序列再查一次。

## (11) 檢查清單與 AGENT
`sikulix-maintain-checklist` 11 組：
1 適用（單行 pointer 註解；子點 3 不適用）｜2 不適用（無新樣板）｜3 適用（精準度優先於延長 timeout；用重試＋幾何修正，不加大 timeout）｜4 適用｜5 適用（不編因果故事，帳本明列無證據）｜6 適用｜7 不適用｜8 不適用｜9 適用｜10 不適用｜11 不適用。

AGENT：P1（執行中程序）適用，見 (10)；P2、P3 於 O2 前後各核對一次。規則 1–8：5（不動 common.py）適用，sha 已驗；6（commit/push 前問使用者）適用；7（無畫面證據不宣稱修好）適用，O3 維持 RED；8（`wait` 不降為 `exist`）適用，O2 以 `method="exist"` 計數淨變動 0 驗證；其餘為流程性規則，無衝突。

## 結論（供 O2）
Y=245；DX=31/139/247/355；milestone dy=49；採 Contract 核准之程式形狀；保留 S2 舊 238 註解於新 else 的 CapturePic 行；補單行 pointer 註解。無外層逾時風險，縮放前提已解決（但仍屬未證實假設，故 O3 保持 RED 待實跑截圖）。

## 附錄：(8) 8 格狀態矩陣（呼叫序列取自 `o2-stubtest-output.txt` 的實際 stub 紀錄；耗時為手算，ε≤0.5s 未實測）

| 格 | 進頁 pic_click | 標題 exists | 里程碑 pic_click | 領取 exist／GetRewardClick | CapturePic | write_log | BackTitle | 耗時 |
|---|---|---|---|---|---|---|---|---|
| A 第1次進頁成功 | 1 | 1 | 4（DX 31/139/247/355, dy49） | 4／4 | PageIn、Claimed | 無 | 1 | 31–114s |
| B 第1次失敗、第2次成功（調度室樣板仍在） | 2 | 2 | 4 | 4／4 | PageIn、Claimed | 無 | 1 | 38–121s |
| C 兩次都失敗 | 2 | 2 | 0 | 0／0 | 僅 GuardFalse | 有（after 2 tries） | 1 | ≈13s |
| D 第1次其實慢進頁（第2輪前調度室樣板已不在→不點擊，改探標題為真） | 1 | 2 | 4 | 4／4 | PageIn、Claimed | 無 | 1 | 37–120s |
| E 同 D 但標題仍為假 | 1 | 2 | 0 | 0／0 | 僅 GuardFalse | 有 | 1 | ≈12.5s |
| F 第2個里程碑 wait 失敗→break | 1 | 1 | 2（第2次失敗） | 1／1 | PageIn、Claimed | 無 | 1 | 14–99s |
| G 點到已領取圖示出現預覽 | 同 A | 同 A | 同 A | 同 A | 同 A | 無 | 1 | 在 A 範圍內 |
| H 四個皆已領取 | 同 A | 同 A | 同 A | 同 A | 同 A | 無 | 1 | 31–114s |

- G／H 在程式碼層無獨立分支（呼叫序列與 A 相同），遊戲內實際反應（提示／預覽／已領取標記）= unknown，依 O3 畫面補。
- 外層逾時：排程器無單輪逾時、GF2.py 區塊外無 timeout → 最壞增加 ≈ +81s／輪，**無逾時被超過**，不構成 finding。
- stub（v2，`o2-stubtest.py`）：獨立分支 A–F＋F1（第 1 個里程碑 wait 失敗）共 7 案，G／H 明確為 A 的 alias（輸入相同、標註「無獨立分支」）；每案輸出計數與預期對照，9/9 PASS（`o2-stubtest-output.txt`）。矩陣中「8/8 格」的意義＝A–F 為獨立分支、G／H 與 A 同序列。
