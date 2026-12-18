# O1 claims audit（執行日 2026-10-15；enumeration）

原始輸出：`O1_baseline.txt`、`O1_raw_c1.txt`、`O1_raw_c1b.txt`、`O1_raw_c2345.txt`、`O1_raw_runselfpvp.txt`（皆在本目錄，命令全文見各檔內 `--` 行）。

**基準**（`O1_baseline.txt`）：TODO.md sha256 `0d7f11d9…016d`；SKILL.md sha256 `0f951a27…fefe`（`i/lf w/crlf`，CR=261，行數 261，位元組 17765，檔尾 `criteria.` 無換行）；第 5 行 `5:CRLF:version: v1.3.4`、第 52 行 `52:CRLF:| \`PokeCard.py\` | … includes LimitEndDate guard |`，皆逐字等於 Contract 起草所載；TODO 第 120 行標題逐字相符。PokeCard.py sha256 `dd6c7bb7…4b6b`（Game repo HEAD `d274376`；該檔 modified，且有他人 session 的暫存檔 `PokeCard.py.tmp.*`、`PokeCard_probe.py` 在同目錄，O2 (g)(iii) 需對照其 sha256）。TODO 計數 `[x]`=21、`[ ]`=75。

## c1：SKILL.md 第 52 行含 `LimitEndDate`，該功能在程式碼與歷史中不存在

| 命令 | 輸出 | 判定 |
|---|---|---|
| `grep -rn LimitEndDate --include=*.py <Game repo>` | `hits=0` | 無 |
| `git -C <Game> log -S'LimitEndDate' --all --oneline` | 無輸出 | 歷史中從未出現（「從未實作」成立） |
| `grep -n LimitEndDate SKILL.md` | 僅第 52 行 | SKILL.md 有此陳述 |
| `grep -n -i -E 'enddate\|end_date\|expire\|deadline\|limit' PokeCard.py` | 22 筆（`grep -c` 實測 22），全為 `limit`（見下） | 見下表 |
| 同樣 pattern（去掉 `limit`）掃 PokeCard.sikuli 目錄 `*.py` 與 `libs/common.py`（`git ls-files '*common.py'` 定位：`Sikulix.dota.v1.4/Sikulix-new/libs/common.py`） | 皆無輸出 | 無 |

PokeCard.py 的 `limit` 命中逐行標記（行號依 sha256 `dd6c7bb7…` 的檔案）：
- 第 515、550、671 行：註解，引用 `plans/pokecard-personalenterlimit-*`（2026-09 的計畫名），**無關**（計畫名稱，非日期守衛）。
- 第 641–691 行：`PersonalEnterLimit()` 函式。讀碼（`O1_raw_c1b.txt` 的 641–692 段）：流程為 `Enter_battle` → `Enter_personal` → 圖片流程 `Enter_battie_limit`／`WheelToTarget_level`／`BattleEnter`，沒有任何日期或時間比較；**無關**（這是「limit 目標」對戰進場流程，與限時終止日守衛無關）。
- 第 1058–1059 行：`elif acc["target"] == "limit": if PersonalEnterLimit(...)`，**無關**（target 分派）。
- 第 1370、1376–1378、1383、1387 行：`RunPool(target="limit", win_target=50)` 呼叫與 log 字串，**無關**。
- 第 1395 行：`#    BattleRepeatLimit(5)`，註解掉的舊呼叫，**無關**。

結論：標「相關」的命中數 = 0。c1 成立：SKILL.md 現行陳述為假，F-1 可為 fix。

## c2：`RunSelfPVP(win_target)` 對所有帳號設 `target="self_pvp"` 後只呼叫一次 `Game_run()`

`O1_raw_runselfpvp.txt`（第 1292–1325 行）：
- 第 1296 行 `for account_name, acc in accounts.items():` 迴圈內第 1297 行 `acc["enable"] = True`、第 1300 行 `acc["target"] = "self_pvp"`、第 1301 行 `acc["win_target"] = win_target`——對 `accounts` 全部帳號。
- 第 1307 行 `Game_run()`，位於迴圈外，函式內唯一一次呼叫（第 1292–1313 行內 `Game_run` 只出現一次）。
- `Game_run()`（`O1_raw_c2345.txt` 的 1228–1268 段）：`while True:` 內 `for account_name, acc in accounts.items():` 輪流處理每個 `enable` 帳號的狀態，直到所有已啟用帳號皆 `idle` 才 `break`。故「accounts interleaved」成立。
判定：已證實。新描述「runs self-PVP for all configured accounts in a single `Game_run()` loop (accounts interleaved)」有行號支持。

## c3：`RunPool(target, win_target, …)` 讓帳號依序各自走 `Game_run()`

`O1_raw_c2345.txt`（第 1269 行起）：
- 簽名 `def RunPool(target="pool", win_target=1, run_account1=True, run_account2=True):`（第 1269 行）。
- 迴圈先把所有帳號 `enable=False`、設 `target`、`win_target`；接著依 `run_account1`／`run_account2` 組成 `run_list`（`["account1","account2"]` 的子集）。
- `for account in run_list:` 內：`accounts[account]["enable"] = True` → `Game_run()` → `accounts[account]["enable"] = False`，即一次一個帳號。
- `accounts` 字典鍵：`grep -n '^    "account[0-9]": {'` → 第 66 行 `account1`、第 87 行 `account2`，共 2 個。
判定：已證實。新描述「runs the selected accounts one after another」有支持，簽名與旗標名稱與程式碼逐字相符。

## c4：TODO 內「navigation 已並行化（selfpvp_s1~s4）」在現行程式碼不成立（不採用）

- `grep -n 'handle_selfpvp_s' PokeCard.py` → `hits=0`。
- `plans/pokecard-selfpvp-s2-fix.md:104` 原文：「- [x] 4-A：架構改回 blocking `PersonalEnterSelfPVP`，timeout 30→90s（commit `9a8ed10`）；`handle_selfpvp_s1~s4` 已整個移除（commit `1e8f64f`）」。
- `git -C <Game> cat-file -t 1e8f64f` → `commit`。
判定：該句過時，不採用。F-2 disposition＝accept。

## c5：`game-sikulix-index` 目錄內除第 52 行外沒有其他 limit 守衛描述，README 不需改

`grep -n -i -E 'LimitEndDate|limit'` 對 README／SKILL／KNOWLEDGE／USER-PROMPT 四檔的全部命中：
- `SKILL.md:10`（`related_skills` 內的 skill 名 `…nikke-limited-event-recapture`）：**無關**。
- `SKILL.md:52`：**相關**（本案修改對象）。
- `SKILL.md:197`（`game-sikulix-nikke-limited-event-recapture` 表列，內含「EndDate expired」，指 NIKKE 限時活動）：**無關**。
- `SKILL.md:216`（「screenshot limits」）：**無關**。
- README、KNOWLEDGE、USER-PROMPT：0 命中。
版本號規則：`skills/asset-set/SKILL.md:177`：「Version lives in this file's frontmatter (`version: vX.Y.Z`). **Bump the version whenever the asset is updated** — … No separate CHANGELOG file …」。故 SKILL.md `v1.3.4` → `v1.3.5`；README 不需改。

## 計數（enumeration 結論）

claims=5（c1–c5）、sources=4（(1) PokeCard.py 工作樹、(2) Game repo git 歷史與 HEAD、(3) `skills/game-sikulix-index/` 目錄各檔、(4) `skills/asset-set/SKILL.md` 版本號規則）。輔助證據（不計入 sources）：`TODO.md`、`plans/pokecard-selfpvp-s2-fix.md`、`libs/common.py`（為 c1 的補掃，歸入來源 (2)／Game repo 範圍內的輔助檔）。

checked: claims=5 sources=4
