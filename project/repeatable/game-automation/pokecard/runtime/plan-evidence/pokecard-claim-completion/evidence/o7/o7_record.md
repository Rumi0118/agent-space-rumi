# o7_record.md（O7：PokeCard.py 完整性／備份／IDE／C9）

記錄時間：2026-11-01 03:48（E5）。結論：對既有 .py 的改動 0 項；全部可量測的完整性檢查通過。

## 1. 備份（C2）
- 路徑：`D:\GameKnownGood\PokeCard\2026-11-01_0145\`（E0 建立；性質為 PRE-CHANGE 備份，不是 known-good，沒有跑 known-good.ps1）。
- 內容：Sikulix-new 的 PokeCard.sikuli、libs、PokeCardTest.sikuli、PokeCardProbe.sikuli。
- 數量：230 檔／18,466,484 bytes；另加 `PRE-CHANGE.txt` 說明檔後為 231 檔／18,466,744 bytes。兩組數字相差 1 檔／260 bytes，與 PRE-CHANGE.txt 的大小（260 bytes，2026-11-01 01:45:36）相符（本次重新量測：231 檔／18,466,744 bytes）。逐檔 hash 比對 0 不符（E0 記錄於 `..\runs.md` §1）。
- E2 之後只新增 `PokeCardProbeMail.sikuli\PokeCardProbeMail.py`（新檔），未修改任何既有檔；備份時 PokeCard.py sha256 與現在相同，故未另做備份。

## 2. sha256 前後（`sha256_after.txt` 為 E5 量測；before 為 `..\baseline\baseline_sha256.txt`）
| 檔 | before | after | 相同 |
|---|---|---|---|
| PokeCard.py | A14498D7B4F8B1CB… | A14498D7B4F8B1CB18EBAE7D1268CBADA30FFA6327C77EBBFB374E0C6C723376 | 是 |
| PokeCardTest.py | 4845FD778D6E4E92… | 4845FD778D6E4E92D7CBC177D5D7B1E9FCFA897E4D73C79BE42DC5EB42754A6A | 是 |
| PokeCardProbe.py | 68AFD751F8A89F60… | 68AFD751F8A89F60C26669055EC82FDC7CB20DB6F29F52FAD5FC73688DA94F80 | 是 |
| libs\common.py | FD26317EF65F665B… | FD26317EF65F665B148D23A00E73E0C232E562B13A138B5636FFE2EB54050FEC | 是 |
| PokeCardProbeMail.py（新檔） | 不存在 | E8F87C3FF18CD20501490326022284478048E336999764B9FCA4A0727EA243D8 | n/a |

- `fc /b evidence\baseline\PokeCard.py <live PokeCard.py>` → 「FC: no differences encountered」（03:48:14，`compile_out.txt`）。diff＝0。
- PokeCardTest.py、PokeCardProbe.py、common.py 各自 sha 與 baseline 相同，不需另跑 diff。

## 3. def 數
- PokeCard.py：baseline 69／live 69（`Select-String '^\s*def '`）；LF 行數 1617／1617。
- PokeCardProbeMail.py：17 個 def、394 行（LF 計數）。
- libs\common.py：24 個 def、780 行（僅記錄，未變）。

## 4. compile()
- 見 `compile_out.txt`。Blender Python 3.11.7 `-I`：5 檔以正確解碼重跑後全 COMPILE_OK。第一次執行時 PokeCardProbe.py 以 utf-8 解碼，回報 COMPILE_FAIL（`SyntaxError: invalid non-printable character U+FEFF`）；該檔帶 BOM（重跑量測 bom=True），改用 utf-8-sig 解碼重跑為 COMPILE_OK。兩次輸出保留於 `compile_out.txt`（第一段只刪除 `lines=` 欄位，其餘原樣）。該檔 sha256 與 baseline 相同，內容未動。`compile_out.txt` 第一段原有的 `lines=` 欄位（PokeCard.py 1580、PokeCardProbeMail.py 383）已刪除：重新計數 LF 為 1617／394，splitlines 同為 1617／394，1580／383 無法用任何已試條件（空白行、純空白行、註解行、def 行）重現，原計數方法未留存，不採用。正確行數＝LF 計數（PokeCard.py 1617、PokeCardProbeMail.py 394）；python `split('\n')` 會多算 1（1618、395）。
- 限制：這是 py3 語法檢查，不是 Jython 2.7 的證明。PokeCardProbeMail.py 的 Jython 相容性以其實際 live run 跑完為準（E2 兩次、gift 一次、settle 一次；O4a 那次用的是既有 harness，不經此腳本）；PokeCard.py 未改，沒有新的 Jython 風險。

## 5. IDE 已關閉記錄（C2）
- E5 03:46:16 與 03:48:14 兩次量測：`java`／`javaw` 行程 0 個；視窗標題含 Sikuli／PokeCard／.py 的行程 0 個。
- 量測當下沒有 IDE 行程可持有舊內容（對照 MEMORY 的 stale save 事件）。本次未開啟 IDE。

## 6. C5 狀態（E5 結束時）
- `java -r` 行程 0；`RemoteRun_lock.txt` 不存在（`Test-Path` False）；無等待者。
- 三次 live run（gift L1 03:31:57–03:33:00、O4a L2 03:34:27–03:36:51、settle L3 03:39:55–03:42:15）前後狀態見 `..\runs.md` §20。

## 7. C9 manifest 比對
- `manifest_after_recomputed.txt`（39 條，非目標 .py）vs `..\manifest_before.txt`（39 條）→ `Compare-Object` 差異 0。
- 舊檔 `..\manifest_after.txt`（E2 產生，42 條）與 before（39 條）做 `Compare-Object`：僅多出 3 條（皆在 after 側）：PokeCard.sikuli\PokeCard.py、PokeCardProbe.sikuli\PokeCardProbe.py、PokeCardTest.sikuli\PokeCardTest.py。這 3 個路徑在 before 清單中不存在，在舊 after 清單中存在；其 sha256 與 baseline 相同（見 §2）。其餘 39 條逐行相同。正式 C9 比對改用重算的 39 條版本（上一條，差異 0）。舊檔與 before 的清單涵蓋範圍不同的原因未追查。

## 8. PokeCardProbeMail.py 沿革（新增檔，非既有檔改動）
- sha 沿革：`08095D84…`（E2 第一次 run）→ `C3650A53…`（E2 第二次 run）→ `451FD21C…`（加 gift 階段）→ `E8F87C3F…`（加 settle 階段，最終）。
- 加入 gift／settle 階段的原因（事實）：O6 與 O4a 需要的畫面（兌換處、一覽／每日分頁）原 mail／task 階段沒有取到。兩階段皆唯讀（不點領取）。
- 這兩次額外 live run 與探針編輯在 final_report 的偏離清單中揭露。

## 9. O2 的 fix finding 與承載者（2026-11-01 重做追加）
- O2 的 fix 有 2 筆：L1014（舊 `_claim_all_reward_tracks` 失敗路徑）與 L1394（`handle_daily_reward` 計時離開），與 O1-17 屬同一組三件套（`..\dispositions.md` §1.2）。
- 承載者：O4a（`..\o4\finding_map.md` §5）。修法由 PokeCard.py:1399 已呼叫的既有 `daily_reward_v2` 承接（R1 保留 v2 呼叫，`..\rulings.md`）；本計畫沒有新 diff，PokeCard.py sha256 `A14498D7…` 前後相同，與 baseline `fc` 差異 0。
- O4a 的判定為 RED（`..\o4\finding_map.md` §5.4）。Contract O7（L180–187）要求 O2 的 fix finding 有 O4／O5／O6 outcome 明確承接其修法，並未要求該 outcome 為 GREEN。QA 第二輪（2026-11-01）依此裁定 O7 判 GREEN（本人原自評 RED，已依裁定改判）。fix 且 0 diff：以既有 v2 承接，「以 diff 為證」只剩承載者聲明；承載者聲明見本節上一條（O4a）。O7 判 GREEN 不改變 O4a 為 RED，計畫不能宣告完成。
- 其餘 O7 檢查（C1–C3、C6、C9）本節以上各段的結果不變：備份存在、diff＝0、IDE 關閉紀錄、C9 manifest 39 對 39 差異 0（重做時重算見 `..\runs.md`）。
