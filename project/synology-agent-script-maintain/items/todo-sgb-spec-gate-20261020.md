---
status: todo
original_date: 2026-10-20
source: /auto-project-run 2026-10-20 使用者焦點「希望先完成 synology-git-backend 新 SPEC 的CHECK 然後再用 CHECK 來協助 SPEC 的實現」＋同日 AskUserQuestion 裁示
spec: ../Synology-git-backend-SPEC.md
---

# 先建 /sgb-spec-gate（SPEC 合規檢查），再用它驅動 SPEC 實作

## 觀察到的現象

- [[todo-sgb-publish-contract-spec-20261020]] 的 Contract（AC16）把 `/sgb-spec-gate` 排在所有修改之後，gate 只當收尾驗收；實作期間沒有可機械重跑的「目前還差哪些」清單，只能靠人讀 Contract 24 條逐項對照。
- 同一 item 涵蓋的 19 個症狀 item（見該 item「可能被本項涵蓋的既有待辦」）都是「改完 backend 沒有固定檢查 → 契約缺陷反覆出現」的結果；2026-10-20 另一 session 新增的 `rebase-continue`（v2.18.0）也是在沒有 SPEC gate 的情況下加入的 mutating action。

## 機制缺口

backend 沒有「每次修改都檢查是否符合 SPEC」的固定檢查；SPEC 合規只能事後人工驗證。

## 方向（使用者 2026-10-20 裁示）

先做 CHECK，CHECK 對現行 backend（v2.18.0 起點）跑出的 FAIL 清單即紅燈基準；主 item 的 Plan 改為「逐條把 gate FAIL 修到 PASS」，主 item AC16 變成收尾確認（gate exit 0＋subagent sgb-2..9 全是）。

範圍（使用者選「機械腳本＋題目＋指令檔＋manifest（建議）」）：依主 item C 節設計草案：

- 機械腳本 `skill/synology-git-backend/tests/spec-gate/check-sgb-spec.ps1 -SpecPath -BaseRef -DeployRoot`：輸出 MISMATCH/INFO/OK、exit 0/1，exit code 即 `sgb-1` 答案。結果 JSON 欄位（SPEC §6）與 DryRun（SPEC §5）檢查立即強制：未達成即 MISMATCH。
- `skill/synology-git-backend/SKILL.md` 新增 `## SPEC gate (/sgb-spec-gate)` 節，題目 sgb-1..9（英文 ASCII；回答格式與 PASS/FAIL 規則引用 `[[gate]]`，不複製；不另建 CHECKLIST.md）。
- `commands/sgb-spec-gate.md`＋`install/manifest/install-items.json` 的 `type: command` 項目＋部署副本與來源 byte-equal。
- 本項不修 backend 本體：gate 對現行 backend 必然 FAIL，這是預期的紅燈基準，不是本項失敗。

## 完成條件

- 腳本對現行 backend 實跑，完整輸出（MISMATCH 清單）記錄於本 item，並逐條對應到主 item Contract 的 AC 編號，作為主 item Plan 的修正清單。
- 自我驗證：(a) 用一個最小的合規 fixture（或暫存修改副本）證明每類檢查在「合規」時會 OK、「故意破壞一項（如移除一個 JSON 欄位、某 mutating action 不讀 `$DryRun`）」時會 MISMATCH，避免 gate 恆 FAIL 或恆 PASS；(b) 離線執行、不連網、不寫 repo 內 tracked 檔。
- 新鮮 subagent 確認 sgb-2..9 題目每題都能用是／否回答、引用的 SPEC 章節存在（題目本身的答案在主 item 實作完成時才答）。
- 不碰範圍同主 item AC20：不改 hooks、呼叫端、其他三個 repo、allow rule。

## 與主 item 的關係

主 item [[todo-sgb-publish-contract-spec-20261020]] 已完成 Contract（commit 735bed8，GREEN），停在 Plan 之前。本項完成後主 item 才進 Plan，Plan 以本項的 MISMATCH 清單為輸入。

## 追加（2026-10-21，/auto-project-run 第 3 輪）

- 現行 backend 已是 v2.18.1（SKILL.md frontmatter），`rebase-continue` 在 v2.18.1 另加了「push 被拒時 pull --rebase --autostash 一次再推」。gate 的 mutating action 清單須涵蓋 24 個 action 全部（含 `rebase-continue`），紅燈基準以 v2.18.1 實跑，不是 v2.18.0。
- close-check-rumi 發現（NAS `project/close-check-rumi/items/close-check-rumi-item-20261021-004000-a3f7-*.md`）：帶 `-Force` 發布時不寫 `.basehash`。屬 SPEC §4「`-Force` 不可當一般故障排除」＋§8 第 6 類（baseline）的範圍；gate 可加一條機械檢查（每個寫入路徑在 `-Force` 分支仍更新 sidecar），對應到主 item 的 AC 由本項實跑後決定，不在本項修 backend。
- 本機未建 `%APPDATA%\synology-git-backend\config.json`：gate 腳本為離線檢查，不依賴 identity config；實跑發布時須顯式傳 `-RemoteHost/-Port/-SshUser/-SshKey`。
