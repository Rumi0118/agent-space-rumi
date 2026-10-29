---
name: feedback-replace-all-for-repetitive-substitutions
description: 同一字元/字串在檔內多處出現且要一致替換時，Edit replace_all 一次到位，別逐個 Edit
metadata: 
  node_type: memory
  type: feedback
  originSessionId: a724366d-7744-47e2-8b0d-1d74b4c22501
  modified: 2026-08-09T05:51:44.573Z
---

# 重複字元替換用 replace_all，別逐個 Edit

遇到同一 pattern 在單檔內多處出現需要一致替換（例如 mojibake 修正、變數改名、術語統一），**第一手就用 Edit `replace_all: true`**，不要一個個位置 Edit。

**Why**：2026-08-09 delegation-maintenance 重構時，SKILL.md 內 30 個位置有 `??` mojibake（em-dash 亂碼）。我一開始逐個 Edit 修了 3 處才想到 replace_all——那 3 次 Edit 完全可省。單一 replace_all Edit 可一次搞定全部 30 處。

**How to apply**：
- Grep 該檔看 pattern 出現次數
- 次數 > 1 且語意等價 → 直接 replace_all
- 次數 > 1 但語意不同（部分要改、部分不改）→ 先用夠長的 unique surrounding context 拆成幾組 replace_all，或退回單點 Edit

**判準**：出現次數，不是「修起來麻不麻煩」的直覺。3 個位置 = replace_all；30 個位置更是 replace_all。

**反例**：`??` 也可能是 PowerShell null-coalescing operator（PS 7+）。跨語意的 pattern 不能盲目 replace_all。先 Grep 上下文確認。
