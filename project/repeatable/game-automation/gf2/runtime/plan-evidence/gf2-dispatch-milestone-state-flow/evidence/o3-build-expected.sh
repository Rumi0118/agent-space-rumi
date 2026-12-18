#!/bin/bash
# O3: rebuild expected GF2.py = GF2.py.before + (jia) + (yi) from the Contract text (YAML 6-space indent stripped)
set -e
cd /c/ClaudeCode/workflow-backup/plans/gf2-dispatch-milestone-state-flow
C=gf2-dispatch-milestone-state-flow.md
B=evidence/GF2.py.before
# (jia): Contract lines 64-82 (DispatchPopupClose 11 lines, blank, DispatchScrollDiag 7 lines)
sed -n '64,82p' $C | sed 's/^      //' > evidence/o3-block-jia.txt
# (yi): Contract lines 86-104 (FLOW block + run_flow + break, 19 lines)
sed -n '86,104p' $C | sed 's/^      //' > evidence/o3-block-yi.txt
{
  sed -n '1,110p' $B
  cat evidence/o3-block-jia.txt
  echo
  sed -n '111,245p' $B
  cat evidence/o3-block-yi.txt
  sed -n '256,$p' $B
} > evidence/GF2.py.expected
echo "jia lines: $(wc -l < evidence/o3-block-jia.txt)  yi lines: $(wc -l < evidence/o3-block-yi.txt)"
echo "before LF: $(wc -l < $B)  expected LF: $(wc -l < evidence/GF2.py.expected)"
