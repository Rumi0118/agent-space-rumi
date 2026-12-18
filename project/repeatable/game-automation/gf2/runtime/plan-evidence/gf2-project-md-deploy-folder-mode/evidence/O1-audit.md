# O1 盤點結果（2026-10-15，改動前）

指令與逐字原始輸出見同資料夾 `O1-raw.txt`（Git Bash 產生，指令逐字照 Contract O1 scope）。本檔是逐項枚舉、分類與判定。

## 結論

- (c1)–(c4) 原始輸出支持「資料夾模式、`.skl` 不在執行路徑」：5 支 `.bat` 都是 `runsikulix.cmd" -r ..\<Name>.sikuli`；`game-scheduler.ps1` 內 `.skl` 計數 0，且 `GF2 = Join-Path $SKLDir "GF2.bat"`（:68）；`SKL\*.bat` 與 `game-scheduler\*.ps1` 內沒有任何檔含 `GF2.skl`。→ 不阻擋 O2。
- `checked` = (a)2 + (b)14 + (c)5 + (d)2 + (e)4 = **27**。所有計數與 Contract 預期一致，**無差異**。唯一的小插曲見 (c1) 註記。

## (a) `grep -rn 'GF2\.skl'`（預期 2 列）→ 實際 2 列，相符

| # | 命中 | 分類 |
|---|---|---|
| a1 | `agent/PROJECT.md:20` | fix（O2） |
| a2 | `agent/PROJECT.md:101` | fix（O2） |

## (b) `重打包|Compress-Archive|\.skl`（預期 14 列）→ 實際 14 列（`[列數=14]`），相符

fix 2、defer 2、accept 10。PROJECT.md 的命中只有 :20 與 :101 兩列，沒有「其他命中」。

| # | 命中 | 分類 | 理由 |
|---|---|---|---|
| b1 | `agent/AGENT.md:20`（P1 規則：不要改 `GF2.py`、不要重打包 `.skl`） | defer（F-2） | 硬性規則檔，字面「不要重打包」在 folder mode 下無害（反而更保守），不在本 Contract 三處範圍；註：grep 樣式不含「打包」，AGENT.md 的 P2「打包衝突」行不在 14 列內，只靠 F-2 手動登記 |
| b2 | `agent/PROJECT.md:20`（觸發列 → `SKL\GF2.skl`） | fix（O2） | 與 (c1)–(c4) 活實況衝突 |
| b3 | `agent/PROJECT.md:101`（§5 第 3 步 `Compress-Archive` 重打包覆蓋） | fix（O2） | 與活實況衝突；:102 第 4 步「解壓驗證」雖不在 grep 命中內，同屬此流程，Contract O2 一併改 |
| b4 | `archive/2026-09-17-old-storage-style/INDEX.md:20`（「`.skl` 打包部署」） | accept | 歷史副本（舊儲存樣式封存），描述封存當時的文字，不改 |
| b5 | `archive/…/RESUME.md:41`（F4：GF2 正在跑→不可改碼／重打包） | accept | 歷史記錄，描述當時的校對結果 |
| b6 | `archive/…/RESUME.md:54`（改 `GF2.py`／重打包 `.skl` 前檢查 IDE） | accept | 歷史記錄；規則本身是「先檢查再動手」，字面無害 |
| b7 | `archive/2026-09-20-item-split/todo-market-weekfree-not-found-mon-thu.md:92` | accept | 歷史記錄，且內文已寫「folder mode 直接生效，不用打包 `.skl`」，與活實況一致 |
| b8 | `items/done-f4-execution-environment-check.md:8` | accept | 已完成項目的歷史記錄（當時 GF2 在跑） |
| b9 | `items/done-f5-blank-sikulix-ide.md:12` | accept | 已完成項目的歷史記錄；規則是「先檢查再動手」 |
| b10 | `items/todo-f3-special-event-dates.md:38` | accept | 歷史記錄，且內文已寫「`GF2.py` 就地生效，不需要重打包 `.skl`」，與活實況一致 |
| b11 | `README.md:9`（職責描述「`.skl` 打包部署」） | defer（F-6） | GF2 專案資料夾內的現行說明，與 folder mode 實況衝突；為了本 Contract 只改 PROJECT.md 三處，登記 defer，由後續獨立項目處理（單獨一列，未併入 accept） |
| b12 | `runtime/PROCESS_LOG.md:287` | accept | 歷史流水記錄，且內文已寫「folder mode 直接生效，不用打包 `.skl`」，與活實況一致 |
| b13 | `runtime/PROCESS_LOG.md:650` | accept | 歷史流水記錄，且內文已寫「原地、不重打包 `.skl`」，與活實況一致 |
| b14 | `STATE.md:14`（10-07 更正段，「`.skl` 不用重打包」） | accept | 歷史記錄，與活實況一致 |

## (c) 活的部署實況 5 項（逐項原始輸出見 `O1-raw.txt`）

| # | 項目 | 結果 | 與預期 |
|---|---|---|---|
| c1 | 5 支 `.bat` 的 `runsikulix.cmd -r` 行 | GF2／Bahamut／Ankulua／Nikke／PokeCard 全部是 `"…\SKL\runsikulix.cmd" -r ..\<Name>.sikuli`（第 2 行） | 相符。註記：行內引號在 `cmd` 與 `-r` 之間（`runsikulix.cmd" -r`），第一次用字面樣式 `'runsikulix.cmd -r'` grep 為 0 命中，原因是引號、不是缺該行；改用 `'runsikulix.cmd" -r'` 後 5 支皆命中；另貼 `GF2.bat` 全文 4 行 |
| c2 | `SKL\GF2.skl` 的 `ls -l --time-style=long-iso` | `1451801` bytes、`2026-07-21 01:17` | 相符 |
| c3 | `grep -c '\.skl' game-scheduler.ps1` | `0`（grep exit 1 為「無命中」） | 相符；補充 `game-scheduler.ps1:68` `GF2 = Join-Path $SKLDir "GF2.bat"` |
| c4 | `grep -rl 'GF2\.skl' SKL/*.bat game-scheduler/*.ps1` | 無輸出（0 檔） | 相符 |
| c5 | 引用先例 | `plans/gf2-market-weekfree-tier-selected-check/…md` 第 24 行原文（「部署定義：`GF2.bat` 是 `runsikulix.cmd -r ..\GF2.sikuli` 直接跑資料夾，`SKL\GF2.skl` 已停在 07-21、不重打包…」）與 `plans/gf2-dispatch-click-frame-and-capturepic-path` 的 F-5 列（第 5、33、88 行等，disposition＝defer） | 相符 |

## (d) 共享層同型說法 2 處（只登記，不處理）

| # | 位置 | 原文（`O1-raw.txt` 亦有） | disposition |
|---|---|---|---|
| d1 | `skills/game-sikulix-index/SKILL.md`：:150，另 :98–100 | :150 `git add GF2.sikuli/GF2.py GF2.sikuli/GF2.skl`；:98–100 `SKL\Ankulua.skl` + `.bat`、`SKL\Bahamut.skl` + `.bat`、`SKL\PokeCard.skl` + `.bat` (manual trigger only) | F-3 defer（整檔，共享 skill 不在本專案管轄） |
| d2 | `llm-wiki/wiki/game-automation-system.md:605` | 「封存過程完全沒有動到 `GF2.py`/`GF2.html`/`SKL/GF2.skl`，GF2 維持原封不動持續運作。」 | F-4 accept（歷史敘述，描述封存當時狀況） |

## (e) 基線 4 檔（perl 計數；`git status --short` 皆為空）

| 檔 | CR LF | 預期 | git status |
|---|---|---|---|
| `agent/PROJECT.md` | 139 139 | CR=139、LF=139 | 空 |
| `STATE.md` | 0 117 | CR=0、LF=117 | 空 |
| `USER-PROMPT.md` | 0 99 | CR=0、LF=99 | 空 |
| `runtime/PROCESS_LOG.md` | 809 809 | CR=809、LF=809 | 空 |

`PROJECT.md` 改前 sha256 = `b5ed32f1ca923d134409aa2c1b8a5aa7d1cc12f99ac7f290136fcd73a093e147`；`cp` 到 `evidence/PROJECT.before.md` 後 `cmp` 位元組相同、sha256 相同。

## Findings 與 disposition

| ID | 內容 | disposition |
|---|---|---|
| F-1 | `PROJECT.md:20` 同格「排隊不 skip」過期（game-scheduler v1.4.0 已移除排隊層） | defer（O2 不得動，O2 驗證 (6) 檢查字樣仍在） |
| F-2 | `agent/AGENT.md` P1／P2 字面「重打包 `.skl`」「打包衝突」 | defer |
| F-3 | `skills/game-sikulix-index/SKILL.md` 整檔 `.skl` 說法（:98–100、:150） | defer |
| F-4 | `llm-wiki/wiki/game-automation-system.md:605` 歷史敘述 | accept |
| F-5 | `SKL\GF2.skl` 檔案殘留（1451801 bytes，2026-07-21） | accept（不刪、不動） |
| F-6 | `gf2/README.md:9`「`.skl` 打包部署」 | defer |
| 其餘新發現 | 無 | — |
