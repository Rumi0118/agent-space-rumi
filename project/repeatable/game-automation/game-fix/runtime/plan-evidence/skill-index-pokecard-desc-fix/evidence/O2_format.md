== date
date +%F => 2026-10-15
NORM_EQUALS_FIXED
DATE_MATCHES_date_F
== counts
[x]: 22 (before 21)
[ ]: 74 (before 75)
== SKILL line52 / fields
0
6
6
5:version: v1.3.5
0000000   5   :   v   e   r   s   i   o   n   :       v   1   .   3   .
0000020   5  \r  \n

== 補記：命令全文（QA 執行後審核 D-A）
date +%F
NEW=$(sed -n 120p TODO.md)
NORM=$(printf '%s' "$NEW" | sed -E 's/已完成 [0-9]{4}-[0-9]{2}-[0-9]{2}：/已完成 DATE：/')
[ "$NORM" = "$FIXED" ] && echo NORM_EQUALS_FIXED   # FIXED = Contract (e) 固定字串
case "$NEW" in *"已完成 $D："*) echo DATE_MATCHES_date_F;; esac   # D = date +%F 輸出
grep -c '^- \[x\] ' TODO.md ; grep -c '^- \[ \] ' TODO.md   # 改前以同命令對 TODO.full.before.md 實測 21 / 75
grep -c LimitEndDate skills/game-sikulix-index/SKILL.md
sed -n '51p;52p' skills/game-sikulix-index/SKILL.md | awk -F'|' '{print NF}'
