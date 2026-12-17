# F2 — `game-sikulix-gf2` SKILL frontmatter 缺欄位，`Skill()` 載不進來

**狀態**：待辦（open）
**發現日期**：2026-08-28

## 內容（原 `RESUME.md` F2 逐字保留）

`skills/_inbox/game-sikulix-gf2/SKILL.md` frontmatter 只有 `version`，缺 `name`/`description` → `Skill()` 載不進來。

**disposition**：open——修復 promote？還是退役？待使用者決定。

## 待使用者決定

- `game-sikulix-gf2` skill 修復 promote，還是退役併入本專案（`agent/PROJECT.md` 已是校對過的權威版本）？

## 裁示結果（2026-11-09）
- 使用者選「修好放回去」：補 frontmatter 讓 `skills/_inbox/game-sikulix-gf2` 能載入。尚未動手。

### 執行狀況（2026-11-09）
- 跑 `/skill-promote game-sikulix-gf2` 被擋：`skills/_registry/reports/game-sikulix-gf2.md` 的處置是 `PARKED`，不是 ACCEPT 等合法值，且 frontmatter 仍只有 `version`。未動任何檔案。
- 待做：補 `name`/`description` frontmatter、把報告處置改為 ACCEPT、registry 補卡片、再 promote。這幾步會動共用的 skills 登記，尚未取得你對「改報告處置」的確認。


## 裁示結果（2026-11-09）
- 使用者再裁示：「可以，改成接受並補欄位」→ 將 reports/game-sikulix-gf2.md 處置改 ACCEPT、補 SKILL.md frontmatter name/description、跑 /skill-promote。

## 執行結果（2026-11-09，game-fix 前置）
- 報告處置改 ACCEPT；`SKILL.md` frontmatter 補 name/description、Loading 第 1 步改指向本檔說明（PURPOSE.md 已封存到 `\192.168.14.14\OldData\game-fix\gf2\2026-11-09\skills\game-sikulix-gf2\`，MANIFEST 已寫）；目錄從 `_inbox/` 移到 `skills/game-sikulix-gf2/`；registry.yaml 加 card（capability／active）；抽出義務追加到 extracted-obligations.md；game-sikulix-index 的 parked 表該列已更新。
- 未做：skill-promote 的「claude-backup commit-push」步驟（使用者規定不 git）。
- 未驗證：新 session 是否能 `Skill("game-sikulix-gf2")` 載入（本 session 清單未刷新）。CODE INDEX 為舊版 756 行，行號已過期，本次不重生（義務已列入 extracted-obligations）。
- 狀態：已落地待新 session 驗證載入；不寫「已修復」。

## 裁示結果（2026-11-11（/game-fix --all 階段 B））
使用者選「全部改成 done，並把舊證據封存到 OldData (Recommended)」：本 item 改名 done-、舊證據依規則 9 封存；再現則重新開案。
