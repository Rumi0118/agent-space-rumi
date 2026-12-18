# O1 enumeration（23 項；逐項實際開檔／執行核對）

N = `<DROPBOX-ROOT>/Game/Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py`

## (a) `grep -n 'timeout *=' Nikke.py`：6 行
| # | 行 | 數字 | 註解 | 判定 |
|---|---|---|---|---|
| a1 | :120 | `126 * 60` = 126 分 | 126 分鐘 | 一致 |
| a2 | :150 | `15 * 60` = 15 分 | 15 分鐘 | 一致 |
| a3 | :389 | `5 * 60` = 5 分 | 5 分鐘 | 一致 |
| a4 | :461 | `5 * 60` = 5 分 | 5 分鐘 | 一致 |
| a5 | :976 | `5 * 60` = 5 分 | **15 分鐘** | **不一致** |
| a6 | :1206 | `15 * 60` = 15 分 | 15 分鐘 | 一致 |
實測 = 預期（5 一致、1 不一致 :976）。

## (b) `MissionSpeEnter()` 函式體（:974-983）：1
`timeout` 於本函式出現 3 次：:976 賦值、:982 `if time.time() - start_time > timeout:`、:983 的 log 字串 `'MissionSpeEnter timeout'`（字串，非變數引用，不含分鐘數）。`break` 緊接其後。無其他引用，無其他分鐘語意。

## (c) sikulix-maintain-checklist 11 組：11
1. 群組1 修復註解紀律：不適用——只改既有註解，不新增修復指標註解。
2. 群組2 check-fallback：不適用——未動 FLOW。
3. 群組3 精準度優先於延長 timeout：不適用——不調整 timeout 數值，只改註解。
4. 群組4 find vs exists：不適用。
5. 群組5 多症狀分開：適用——只處理 F9，不併 F1/F2/F6。
6. 群組6 HEAD 快照隔離：適用——單點 Edit 保留 WIP；game 倉不 commit。
7. 群組7 使用者範例先查出處：不適用。
8. 群組8 簡化 vs 減少 state：適用（對照）——非點擊流程，無 STATE FLOW 對象。
9. 群組9 成功後單次確認閘：不適用。
10. 群組10 跨帳號長呼叫：不適用。
11. 群組11 Pattern 2 find 誤套多 click：不適用。

## (d) 基線：1
- sha256 `2546ce9132ba52d5effb30880bc5ef613739c19966b6e406ac8b4bb15d69628b`（與起草參考值相同）；64644 bytes；CR=0、LF=1385。
- `git diff -U0`（game 倉）：**20 hunk**；`84 insertions(+), 35 deletions(-)`；全文 `O1-baseline-gitdiff-U0.txt`。（run 2 的 O1 為 18 hunk／77+；之後含 run 1/2 的 +7 與其他 WIP，如實記錄為新基線。）
- before 快照：scratchpad `f9.before.py`；`jy_compile.py` 複本 sha256 `f3b543c7…8eb2` 與原檔一致；Jython 編譯 before：`COMPILE_OK`。

## (e) P1 前置：1
`Get-CimInstance Win32_Process`（java）：PID 4336 空白 IDE（無 `-r`）、PID 16140 與 10992 為 `-r ..\Ankulua.sikuli`（Ankulua，非 Nikke）。**沒有帶 `-r ...Nikke.sikuli` 者**。

## (f) 既有紀錄：3
1. (f1) `items/todo-missionspe-comment-typo-f9.md`：狀態待辦、disposition accept（順手改、非緊急）；內文行號 :916-917 已過期（實際 :976）。
2. (f2) `agent/PROJECT.md:100` `| MissionSpeEnter | 924 | timeout 寫 5*60 但註解寫「15 分鐘」——註解錯 |`；行號 924 過期（實際 974）。
3. (f3) `STATE.md:134` F9 列「純錯字，順手改，非緊急」；本任務不修改 STATE.md。

## Findings
- F-1 `Nikke.py:976` 註解「15 分鐘」與 `5 * 60` 不符 → **fix**（O2）
- F-2 item 內文行號 :916-917、PROJECT.md 行號 924 過期 → **accept**（不在本任務修；PROJECT.md 該列附加說明）
- F-3 5 分鐘是否為預期逾時值（未判定）→ **accept**（沿用 2026-08-29 accept 裁示）

## 計數：(a)6 + (b)1 + (c)11 + (d)1 + (e)1 + (f)3 = 23
