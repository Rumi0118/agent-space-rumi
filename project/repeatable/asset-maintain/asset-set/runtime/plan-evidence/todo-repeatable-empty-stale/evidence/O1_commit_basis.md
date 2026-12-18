# O1 完成依據 commit 集合（O1 verification (4)）

固定三類，各由 Contract 指定命令唯一決定，輸出全文已重跑如下（2026-10-14）。

## 命令與輸出

甲（repeatable 第一次出現檔案，取輸出第一行）：
`git log --reverse --diff-filter=A --format='%h %ad %s' --date=short -- 'project/repeatable/*/*/*' | head -3`
→ 第一行 `2a24af6 2026-09-02 creditcard-statement-sync: 建立repeatable專案 + …`（第二行 88a313b、第三行 0d551cc，不取）。
證明：`O1_basis_jia_2a24af6.txt`（`git show --stat`：新增 repeatable/creditcard-statement-sync 的 INDEX.md、agent/AGENT.md、agent/PROJECT.md、requirements-raw.md、runtime/PROCESS_LOG.md、runtime/RESUME.md 等）。
註：pathspec `*` 跨 `/`，此 commit 屬舊平面結構時期，依 Contract 仍列入，意義為「repeatable 第一次非空」。

乙（TAXONOMY 改兩桶，取輸出第一行）：
`git log -S'"one-shot"' --reverse --format='%h %ad %s' --date=short -- TAXONOMY.rules.json`
→ 僅一行 `ad1364e 2026-09-08 taxonomy: project-bucket-restructure Checkpoint C — TAXONOMY + MEMORY + 收尾`。
對應 hunk：`O1_basis_yi_ad1364e_TAXONOMY.diff`（刪除 longterm／repeatable／onetime 三列，新增 `project/one-shot/<YYYYMMDD-name>/` 與 `project/repeatable/<domain>/<topic>/`〔含「長期」與「可重複」兩種語意，2026-09-08 合併〕兩列）；`O1_basis_yi_ad1364e_stat.txt`（TAXONOMY.md 14 行、TAXONOMY.rules.json 26 行變動）。

丙（longterm／onetime 消失、內容併入，取狀態 D 的 commit）：
`git log --reverse --format='%h %ad %s' --date=short -M --name-status -- project/longterm/.gitkeep project/onetime/.gitkeep`
→ `ea7438b 2026-08-27`（兩檔皆 A，建立，不列）；`88a313b 2026-09-08 project-bucket-restructure: Checkpoint A — 純搬移（不改內容）`（兩檔皆 D，取此）。
證明：`O1_basis_bing_88a313b.txt`（`git show --stat=200 -M`，135 files changed, 0 insertions, 0 deletions）、`O1_basis_bing_name_status.txt`（135 行）、`O1_basis_bing_longterm_topics.txt`：以 `awk` 抽出「R 狀態、來源 project/longterm/、目的 project/repeatable/」的主題，共 12 個（balcony-succulent、fishtank、fitness、game-scheduler、gf2、home-devices、nikke、pokecard、sikulix-game-automation、sikulix-runcmd-dependency、stock-query-tool、tw-stock-holdings）。
註：`git show -M` 的 stat 中有數行 `project/{longterm/…=> one-shot/…}/agent/AGENT.md`，是 git 對「內容相同的 AGENT.md」誤配的重新命名偵測人為結果（R100 同內容檔），非實際把 longterm 專案搬進 one-shot；12 個主題的目的地以上列 awk 結果為準。

## 驗證

- `git cat-file -t`：2a24af6 → commit；88a313b → commit；ad1364e → commit。
- `git rev-parse --short=7`：2a24af6、88a313b、ad1364e。
- 乙日期：`git log -1 --format=%ad --date=short ad1364e` → `2026-09-08`，與範本寫死的「2026-09-08」相同；88a313b 亦為 2026-09-08。
- 三類無重疊，不合併，共 3 個雜湊。

## 完成依據（依 git log --reverse 由舊到新排列）

1. 2a24af6（2026-09-02）
2. 88a313b（2026-09-08）
3. ad1364e（2026-09-08）

HASHLIST ＝ `2a24af6、88a313b、ad1364e`
