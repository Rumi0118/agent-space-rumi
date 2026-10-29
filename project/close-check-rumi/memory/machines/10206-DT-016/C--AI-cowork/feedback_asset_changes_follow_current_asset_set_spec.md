---
name: feedback-asset-changes-follow-current-asset-set-spec
description: 任何 asset（skill/script/等）改動一律先讀當前 asset-set 操作契約與 SKILL.md 規格，不憑記憶假設檔案清單
metadata:
  node_type: memory
  type: feedback
  originSessionId: cb68d65b-37f8-48df-89ce-73f6e14a394e
  modified: 2026-10-02T04:28:28.791Z
---

任何對 asset（skill-class、script-class 等）的實質改動之前，先讀當前的 asset-set 操作契約與通用規格，不可依記憶裡的舊檔案清單假設。

**【2026-10-02 更新】路徑已搬家**：claude-skills repo 已退役（清空至只剩 `.git`/`.gitignore`）。確認 `agent-framework` repo 下已有 `skills/asset-set/` 這個落點（本次安裝 recon 時見過），取代了下方舊的 `02-project/cases/asset-set/README.md` 與 `03-skills/behaviors/asset-set/SKILL.md` 兩個分離路徑——**但新架構下操作契約與通用規格是否還是兩份分開的檔案、還是已合併進單一 `skills/asset-set/SKILL.md`，本次未逐一核對**，動手前務必 SSH 現查 `agent-framework/skills/asset-set/` 底下實際檔案清單，不要照抄下方舊路徑假設檔名或結構。

**Why:** 2026-08-31 規劃修改 `synocam-lib` skill 時，我依記憶認定 asset-set 四檔是
「SKILL.md / PURPOSE.md / KNOWLEDGE.md / CHECKLIST.md」，並提案寫入「KNOWLEDGE.md 新條目」。
用戶指出新版 asset-set（STATE.md case #7，v0.9.0+）**已退役 PURPOSE.md 與 KNOWLEDGE.md**——
現行規格按 kind 分三種檔案組合（functional: README+USER-PROMPT+SKILL.md；knowledge:
README+USER-PROMPT+CONTENT.md；project: README+USER-PROMPT+STATE.md），且明確**不允許獨立
CHANGELOG.md**（git history 是 audit trail）。這兩則舊 memory（已刪除）本身固化了過期的檔案清單，
是造成錯誤提案的直接原因——記憶是特定時間點的快照，asset-set 這類「自身會演進的方法論」規格
尤其容易在數週內變動。

**How to apply:**
- 改動任何 asset 前，先讀對應的當前操作契約/規格文件（不是查 memory 裡記的檔案清單）
- 若 memory 提到某方法論/框架的具體檔案結構、必填檔名，視為「當時的快照」，動手前務必用來源文件重新確認
- 發現 memory 與當前規格衝突時，修正或刪除該 memory，不要讓兩份互相矛盾的說法並存
