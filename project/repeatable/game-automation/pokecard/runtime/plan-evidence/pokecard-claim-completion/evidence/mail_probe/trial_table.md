# mail_probe 試驗表（O3；E2 第二次 live run，run_id 20261101_025413）

來源：`probe_log.txt`、`trials_raw.jsonl`（6 列）、本目錄 6 組截圖（每組 lobby／panel／pre／post30，共 24 張）、2 張首屏清單截圖。
`checked` = 6（表內 6 列、6 組截圖、2 張首屏清單截圖）。只陳述事實，不下因果結論。

## 1. 起始分類方法（C8／O3）
- 分類只用「點擊前」首屏截圖 `tN_*_pre.png`；事後 30 秒結果另列「事後確認欄」，不回寫起始分類。
- 機器法：離線 NCC（FFT；numpy，Blender Python 3.11.7，唯讀）把完成樣板 `1782816052356.png`（「沒有可領取的道具。」，207x57）比對 `_pre` PNG；門檻沿用腳本 `empty_match` 的 0.70（兩群分數 0.517–0.521 與 0.991–0.993 相隔很遠，門檻取 0.70 或 0.9 結果相同）。像素代理 T（青綠）**未標定**（見 `..\o4\teal_calibration.md`），故分類不用 T，只用樣板 ＋ 目視（unverified.md U3 註記「像素代理未標定」）。
- 目視法：直接看 `_pre` PNG。
- 兩法在 6 列全部一致（下表「兩法一致」欄）。
- 6 列中沒有「有可領項目」「有無法領取項目」的首屏。

## 2. 試驗表（6 列）
| 試驗 | 帳號 | 起始時間 | panel_secs（開信箱到面板出現） | 起始分類（pre 截圖） | NCC（pre PNG／樣板） | 目視（pre PNG） | 兩法一致 | pre 截圖檔 | 事後確認欄（點擊後 30 秒；不改起始分類） |
|---|---|---|---|---|---|---|---|---|---|
| t1 | account1 | 03:12:49 | 4.1 | 其他 | 0.518 | 清單區空白，沒有文字 | 是 | `t1_account1_pre.png` | 腳本點擊落在「領取紀錄」分頁；`t1_account1_post30.png` 顯示領取紀錄分頁（有「已領取」條目）；10 個取樣 `empty_match` 全為 False，`claim_teal`=0 |
| t2 | account1 | 03:13:32 | 2.6 | 其他 | 0.521 | 清單區空白，沒有文字 | 是 | `t2_account1_pre.png` | 同 t1：落在「領取紀錄」分頁；`empty_match` 10/10 False；`claim_teal`=0 |
| t3 | account1 | 03:14:12 | 3.1 | 空信箱 | 0.991 | 「沒有可領取的道具。」 | 是 | `t3_account1_pre.png` | 同 t1：落在「領取紀錄」分頁；`empty_match` 10/10 False；`claim_teal`=0 |
| t4 | account2 | 03:14:53 | 5.5 | 空信箱 | 0.993 | 「沒有可領取的道具。」 | 是 | `t4_account2_pre.png` | 點擊落在灰色「全部領取」按鈕；30 秒內仍為「沒有可領取的道具。」；`empty_match` 10/10 True；`claim_teal`=0 |
| t5 | account2 | 03:15:36 | 2.5 | 空信箱 | 0.993 | 「沒有可領取的道具。」 | 是 | `t5_account2_pre.png` | 同 t4（灰色「全部領取」；仍為空信箱文字）；`empty_match` 10/10 True；`claim_teal`=0 |
| t6 | account2 | 03:16:16 | 2.3 | 其他 | 0.517 | 清單區空白，沒有文字 | 是 | `t6_account2_pre.png` | 同 t1：落在「領取紀錄」分頁；`empty_match` 10/10 False；`claim_teal`=0 |

起始分類計數：空信箱 3（t3、t4、t5）、其他 3（t1、t2、t6）、有可領項目 0、有無法領取項目 0。
panel_secs 最大 5.5 s（t4），沒有 >10 s 的試驗。

## 3. 首屏可見的無法領取項目（每帳號一欄；不寫「不存在」）
| 帳號 | 欄位值 | 檔名 | 說明 |
|---|---|---|---|
| account1 | 首屏未見（僅首屏） | `list_firstscreen_account1.png`（＝t1 pre；sha256 前 8 碼 F4BE5699） | 首屏清單區空白，沒有任何項目文字；因首屏本身是空白，無法據此判斷有無無法領取項目 |
| account2 | 首屏未見（僅首屏） | `list_firstscreen_account2.png`（＝t4 pre；sha256 前 8 碼 D9F56835） | 首屏顯示「沒有可領取的道具。」，沒有看到任何項目列 |

## 4. 結論用語（Contract O3）
6 列起始分類中沒有任何「有可領項目」→ **現況無可領項目，無法重現 10-30 型態**（已列入 unverified.md U4）。

## 5. Findings（每項有處置；皆為事實陳述）
| # | 發現（事實） | 證據 | 處置 |
|---|---|---|---|
| F1 | t1、t2、t6 的 `_pre` 清單區為空白（NCC 0.517–0.521）；同三列的 `_panel.png` 與 `_pre.png` 檔案 hash 相同（F4BE5699／B51ED3ED／3C45B977）。t3、t4、t5 的 `_panel` 與 `_pre` 不同檔。 | `t{1,2,6}_*_pre.png`、`_panel.png`、離線 NCC | 記錄；不下因果結論；擱置（R4）。起始分類按 O3 規則歸「其他」 |
| F2 | 腳本內 `pre` 量測（在 `_pre` 截圖之後才執行）6 列 `empty_match` 全為 True（0.991–0.993），與 F1 三列已存檔截圖（空白）不一致。 | `trials_raw.jsonl` 的 `pre`；離線 NCC | 記錄；以存檔截圖＋離線 NCC 為準（規則：只用點擊前首屏截圖）；探針腳本量測順序為未修缺陷，未改（範圍外） |
| F3 | 腳本 claim 探針相似度門檻 0.5，在 t1、t2、t3、t6 比對到「領取紀錄」分頁（score 0.643–0.651），並點擊該處；該分頁為唯讀紀錄頁。 | `trials_raw.jsonl`（claim_rect [309,809,144,52]／[310,810,144,52]）、`tN_*_post30.png` | 記錄為探針腳本缺陷；4 次點擊均落在紀錄分頁，非 O3 規定以外的遊戲動作造成可見變更（紀錄頁唯讀）；未修（範圍外），列入 unverified.md U5 |
| F4 | t4、t5 的 claim 點擊落在灰色「全部領取」按鈕（score 0.989–0.990），30 秒內清單文字不變。 | `t4/t5_*_post30.png` | 記錄；與空信箱一致；無處置 |
| F5 | 「全部領取」按鈕在 t1、t2、t6 的 `_pre` 首屏沒有出現（空白），而 `pre` 量測當下已有 claim 比對分數。 | `trials_raw.jsonl`、`_pre.png` | 同 F1／F2，擱置（R4） |
| F6 | `claim_teal` 於全部 6 列 pre 與 60 個 post 取樣皆為 0；所有取樣皆為暗態，沒有已知亮態，T 無法標定。 | `trials_raw.jsonl`、`..\o4\teal_calibration.md` | 列入 unverified.md U3 |
| F7 | 開信箱到面板出現 2.3–5.5 s；沒有超時（>10 s）。 | panel_secs 欄 | 無處置 |

## 6. O1 mail_receive findings 重列（來源：`..\episodes.csv`、`..\episodes_report.txt`）
O1 的 `disposition` 欄在 E0 為空白（E0 慣例）；此處重列並附本次處置。

| O1 列（log 日期／session／帳號／時間） | tick 數／Detail 失敗數／結尾 | O1 處置 | 本次（E2）處置與說明 |
|---|---|---|---|
| 10-30 s1 account1 mail_receive 16:22:51–16:23:30 | 2 tick／1 失敗／多tick完成 | 空白（同 O1） | 本探針 6 試驗全無可領項目，無法重現；擱置（R4）；不下因果結論 |
| 10-30 s1 account2 mail_receive 16:28:45–16:42:50 | 35 tick／34 失敗／timeout->STATUS_EXIT | 空白（同 O1） | 同上（無可領項目，無法重現 10-30 型態）；擱置（R4） |
| 10-31 s1 account2 mail_receive 15:59:03–16:00:55 | 4 tick／3 失敗／多tick完成 | 空白（同 O1） | 同上；擱置（R4） |

非 finding 列（一次完成）：10-30 s2 account1 10:49:34、account2 10:50:59。
