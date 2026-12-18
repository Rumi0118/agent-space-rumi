# O2(e) O1 部分 B 在 O2 後的狀態（2026-10-14）

O1 `O1_hunk_audit.md` 共 15 個 hunk；O1 判為「未涵蓋」且 disposition＝fix 的有 4 個（#9 #10 #11 #12）。下表重列這 4 個，指出 v1.3.1 條目（`CHANGELOG.md` 第 3–9 行）的哪一句涵蓋，句子編號對應 `O2_fix_map.md` 的列號。

| # | commit | 檔案 | hunk 標頭 | 改動 | O1 時 | 涵蓋它的新條目句子 | O2 後 |
|---:|---|---|---|---|---|---|---|
| 9 | 2db121a | `pull-scripts.ps1` | `@@ -3 +3 @@` | `$src` → `<NAS-DROPBOX-ROOT>\Game` | 未涵蓋／fix | 第 4 行「`pull-scripts.ps1` 的 `$src` 由 `<DROPBOX-REAL-ROOT>\Game` 改為 `<NAS-DROPBOX-ROOT>\Game`」（fix_map #2） | 已涵蓋 |
| 10 | 2db121a | `pull-scripts.ps1` | `@@ -5 +5 @@` | `$logFile` → `D:\Dropbox\…\0AutoLog\pull-scripts_run.log` | 未涵蓋／fix | 第 4 行「兩支腳本的 `$logFile` 由 `<WORK-SCRIPT>\dropbox-game-bridge` 底下的 `push-log_run.log`、`pull-scripts_run.log` 改到 `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog`」（fix_map #4 #5） | 已涵蓋 |
| 11 | 2db121a | `pull-scripts.ps1` | `@@ -8 +8 @@` | `/XD` → `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog` | 未涵蓋／fix | 第 4 行「`/XD` 排除的 0AutoLog 路徑同步改為 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`」（fix_map #3） | 已涵蓋 |
| 12 | 2db121a | `push-log.ps1` | `@@ -4,2 +4,2 @@` | `$dst` → `R:\CloudData\…\0AutoLog`；`$logFile` → `D:\Dropbox\…\push-log_run.log` | 未涵蓋／fix | 第 4 行「`push-log.ps1` 的 `$dst` 由 … 改為 `<NAS-DROPBOX-ROOT>\Game\Ankulua\0AutoLog`」（fix_map #1）＋ 同一行的 `$logFile` 句（fix_map #4 #5）；此 hunk 含兩件事，兩件都被涵蓋 | 已涵蓋 |

## 其餘 11 個 hunk（disposition 維持 O1 原判）

| # | O1 判定 | disposition | O2 後 |
|---:|---|---|---|
| 1 2 3 4 5 8 14 15 | 涵蓋（既有條目已有對應敘述） | — | 不變（既有條目未動，見 `O2_unchanged.txt` 的 IDENTICAL） |
| 6 7 | 僅註解（空白、註解行） | F-07 accept | 不變 |
| 13 | 僅註解（步驟 1 註解改寫） | F-06 accept | 不變；其「鏡像步驟仍存在」的語意已另由 F-03 的釐清句（fix_map #8–#11）涵蓋，但此 hunk 本身 disposition 仍為 accept |

## 結果

- O2 之後 disposition＝fix 且仍「未涵蓋」的 hunk 數：**0**（O1 時為 4，#9 #10 #11 #12 皆已涵蓋）。
- 8（涵蓋）＋ 3（accept）＋ 4（原 fix，現已涵蓋）＝ 15，與 `grep -c '^@@'` 的 15 相符。
