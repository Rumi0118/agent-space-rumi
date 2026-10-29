---
name: never-offer-direct-governed-asset-edit-as-option
description: 對 governed asset（SKILL.md / KNOWLEDGE.md / CHANGELOG.md / README.md 等有 governance 治理的檔案）提出修法建議時，絕對不要把「直接動手改 X」列為選項——連當「快路徑」提也不行。永遠只提「走治理流程」（asset-set + execute-division + execute-item）。
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a7fc42a2-0487-42f0-abe8-3eecf5d4df6e
  modified: 2026-08-19T06:25:32.799Z
---

當我對使用者提出 governed asset 的修法選項時，「直接動手改 X」這個選項**永遠不要出現**——連「快路徑（不推薦但快）」的框架下也不行。governed asset 的所有修改一律只提「走治理流程」（asset-set + execute-division + execute-item）。

**Why**: 2026-08-19，我在檢查 execute-item v1.1.0 conformance 後，把「(a) 我現在直接動手改 SKILL.md 修 3 處 / (b) 跑 /execute-division 讓 TDD 迴圈整批修」擺成二選一。使用者說：「直接動手改 SKILL.md（C）這種建議永遠不要出現」。同天稍早我剛因為「先直接改 再自我驗證」搞出 sibling asset + plan + execute-target 3 個殘留物、全部得重刪重寫。提供這種選項本身就是在灑「shortcut 是可以的」的種子，即使使用者選了正確選項，選項存在本身就是損害。

**How to apply**:

1. 對 SKILL.md / KNOWLEDGE.md / CHANGELOG.md / README.md 等 governed asset 提修法建議時，**只給治理流程一個選項**（asset-set + execute-division + execute-item）。要選項的話，選擇的是「整改範圍 A 還是 A+B+C」，不是「治理 vs 直接改」。
2. 治理流程之外的 shortcut（直接 Edit / 直接 Write / 手動改 basehash / 手動改 tests/self/）——不擺選項、不提「不推薦但快」、不提「小改可以省略」。想都不要想。
3. 使用者若自己主動說「先直接改」——那是他的授權，可以做（見 [[feedback-governed-asset-edit-via-asset-set-execute-division]]），但主動權在他、不在我。我不主動提。
4. 這條與 [[feedback-governed-asset-edit-via-asset-set-execute-division]]、[[feedback-pasted-frontmatter-is-destination-not-new-asset]] 呼應——它們談的是「不要繞過」，這條談的是「連提都不要提」。
