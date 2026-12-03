---
description: 個人用：收集四台電腦的 MEMORY 快照，逐條歸類回 SKILL 或專案，歸位後從 MEMORY 移除，讓各機規則不再各自為政。
argument-hint: [--collect-only | --apply]（預設：收集＋產出歸類計畫，等你確認才寫入）
---

# /memory-consolidate

目的：每台電腦的 MEMORY 不同步，造成行為落差。本 command 把所有機器的 MEMORY 匯集到同一處、判斷每一條該歸到哪個 SKILL 或專案，讓「規則」住在會同步的資產裡，MEMORY 只留真正個人／機器專屬的事實。

匯集點：agent-space-rumi 的 `project/close-check-rumi/memory/machines/<COMPUTERNAME>/`（遠端 `/home/jenkins/agent-space-rumi/project/close-check-rumi/memory/machines/`）。這是唯一跨機共享的通道，因為各機的 MEMORY 目錄本身不同步。

## 0. Read gate

Read these files with the Read tool: this command file, the `[[asset-set]]` skill's `SKILL.md` and its `README.md`. Then run `check-read.ps1 -Files <all the paths read, comma-separated>` from the `[[asset-set]]` skill's `script/` folder. On `NO`, stop, re-read the missing files and run it again; go on only on `YES`.

## 模式

- 無參數：步驟 1 → 5（收集、讀取、歸類、輸出計畫），停在計畫，不改任何資產。
- `--collect-only`：只做步驟 1～2，用於在其他三台機器上各跑一次，把該機 MEMORY 上傳。
- `--apply`：先做步驟 1～5，使用者確認計畫後執行步驟 6～7。

## 1. 上傳本機快照

1. 列舉本機所有 `~/.claude/projects/*/memory/`（含 `MEMORY.md` 與各 `*.md`），略過空目錄。
2. 複製到本機 clone：`~/.claude/agent-space-rumi/project/close-check-rumi/memory/machines/<COMPUTERNAME>/<project-dir-name>/`。整個機器目錄以本次快照覆蓋；本機已不存在的檔案從快照移除。每台機器另寫 `machines/<COMPUTERNAME>/_snapshot.txt`，記錄時間與檔案數。
3. 以 `synology-git-backend` 發布這些路徑（agent-space-rumi 有常態授權可自動 commit/push）。只 commit 自己的路徑。

## 2. 取得其他機器的快照

fetch／對齊本機 clone 到上游最新（`fetch-upstream-ref` 或 `read -Ref origin/master`），列出 `machines/*/_snapshot.txt`。回報每台機器的快照時間；超過 14 天或不存在的機器標記「缺快照」，提醒使用者到該機器跑 `/memory-consolidate --collect-only`。缺快照不阻擋流程，但計畫中註明「未涵蓋」。

## 3. 讀取並正規化

讀所有機器的所有 memory 檔，每個檔視為一條（或一個 `MEMORY.md` 索引行指向的一條）。記錄：來源機器、來源專案目錄、name、type（user / feedback / project / reference）、內容。

先合併重複：不同機器上 name 相同或內容實質相同的視為一條，標註出現在哪幾台；同 name 但內容衝突的標記「衝突」，列出各版本與修改時間，不自行擇一。

## 4. 歸類

對每一條判斷歸宿，依序套用：

| 歸宿 | 判準 | 動作 |
|---|---|---|
| SKILL | 描述「做某件事該怎麼做／要避開什麼」，且有對應的現有 SKILL（掃 `~/.claude/skills/*/SKILL.md` 與 agent-space-rumi、agent-framework 的 `skill/`） | 併入該 SKILL 的 SKILL.md；慣例見 `asset-set` SKILL（規則放 SKILL.md、累積的踩雷放 wiki） |
| 專案 | 只在某專案成立（路徑、決策、進度） | 寫進該專案的 README／SPEC／item（`~/.claude/agent-space-rumi/project/*` 或 agent-workspace 的專案） |
| wiki | 公司內部踩雷、術語、決策紀錄 | 建議走 `/wiki-save`；本 command 不直接寫 wiki |
| 新 SKILL | 重複出現、跨專案，但沒有現成 SKILL 可放 | 計畫中提議新 SKILL 名稱，不自動建立 |
| 留在 MEMORY | 真的是個人偏好（user）或機器專屬事實（例如本機路徑、帳號位置） | 保留；若是機器專屬，註明機器名 |
| 過期 | 引用的檔案／工具已不存在，或已被取代 | 提議刪除，附驗證依據 |

判斷不了的不要猜，歸「待你決定」。引用具體檔案、函式、指令的條目，歸類前先驗證它還存在。

## 5. 輸出計畫表

輸出一張表，每條（合併重複後）一列：來源機器（幾台）、name、類型、建議歸宿（具體到檔案路徑與要插入的位置）、動作、信心（高／中／低）。同一份表寫進固定檔 `project/close-check-rumi/memory/PLAN.md`，每次執行整份覆寫。表後附：

- 衝突清單
- 缺快照機器
- 「待你決定」清單
- 預期異動的檔案總數

沒有 `--apply` 就停在這裡。

## 6. 套用（僅 `--apply`，且使用者確認後）

1. 逐條寫入歸宿檔案。每個被改的資產一次只改自己的區塊；改 SKILL 前先讀完該 SKILL，避免與既有規則重複或矛盾。
2. 歸宿是 agent-space-rumi 或 agent-workspace 的檔案，依自動 commit/push 規則發布；歸宿是其他 repo（agent-framework、agent-knowledge）只改本機並提醒使用者自行 commit。
3. 從本機 MEMORY 移除已歸位的條目（刪檔並更新 `MEMORY.md` 索引）。其他機器的 MEMORY 本 command 碰不到：在 `machines/<COMPUTERNAME>/_pending-removal.txt` 寫下該機該刪的 name 清單，下次那台機器跑本 command 時，步驟 1 之前先依清單刪除並回報。

## 7. 回報

列出：已歸位條目與落點、仍留在 MEMORY 的條目、待你決定、各機器還需要做什麼（跑 `--collect-only` 或套用 `_pending-removal.txt`）。

## 約束

- 不刪、不改任何 MEMORY 條目，除非 `--apply` 且使用者已確認計畫。
- 不把密碼、token、私鑰內容寫進快照；遇到疑似機密的行，快照中以 `[REDACTED]` 取代並在計畫中標示。
- 快照是備份／比對用，不是 MEMORY 的權威本體。
