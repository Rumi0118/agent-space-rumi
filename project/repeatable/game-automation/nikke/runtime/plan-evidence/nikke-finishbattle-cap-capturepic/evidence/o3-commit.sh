#!/bin/bash
# O3: HEAD-snapshot-isolation commit of the 2 FinishBattle lines (single invocation: snapshot .. G1 G2 G5 hash-object update-index G3 commit)
export GIT_DIR=<GIT-DATA-ROOT>/game-automation.git
export GIT_WORK_TREE=<DROPBOX-ROOT>/Game
SP=/c/Users/<HOME-MACHINE>/AppData/Local/Temp/claude/C--ClaudeCode/bc711829-9e4a-469a-884f-ab8cc542e7b9/scratchpad/fbcap
E=/c/ClaudeCode/workflow-backup/plans/nikke-finishbattle-cap-capturepic/evidence
REL=Sikulix.dota.v1.4/Sikulix-new/Nikke.sikuli/Nikke.py
WT="/d/Dropbox/ImageShare/Dropbox/Game/$REL"
G4HEAD=7e9729958a0881ba5ddc3201b0afc8e5291674e8
G4BLOB=9cabd0ccb8a839e354e782a09da18aec77e44bda
OUT=$E/o3-gates.txt
POST=$E/o3-postcommit.txt
fail(){ echo "!!! GATE FAIL: $1 -- 中止，不 commit" | tee -a $OUT; echo "(若已 update-index，已將 index 還原為 HEAD blob)" | tee -a $OUT
  if [ -n "$STAGED" ]; then git update-index --cacheinfo 100644,$(git rev-parse HEAD:$REL),$REL; echo "index 還原後 cached: [$(git diff --cached --name-only)]" | tee -a $OUT; fi
  exit 1; }
STAGED=""
: > $OUT
echo "# O3 gates $(date '+%F %T')" | tee -a $OUT

# --- snapshot (same moment: HEAD, blob, content)
SNAP_HEAD=$(git rev-parse HEAD)
SNAP_BLOB=$(git rev-parse HEAD:$REL)
git show HEAD:$REL > $SP/Nikke.head.py
echo "snapshot: HEAD=$SNAP_HEAD blob=$SNAP_BLOB (G4: HEAD=$G4HEAD blob=$G4BLOB)" | tee -a $OUT
echo "snapshot sha256: $(sha256sum $SP/Nikke.head.py | cut -d' ' -f1); CR=$(tr -cd '\r' < $SP/Nikke.head.py | wc -c)" | tee -a $OUT

# --- apply the 2 lines (taken byte-for-byte from the worktree :717-718) inside def FinishBattle after 'if tmp>100:'
sed -n '717,718p' "$WT" > $SP/newlines.txt
awk -v nl="$SP/newlines.txt" '
  /^def FinishBattle\(/ {inf=1}
  { print }
  inf && /^        if tmp>100:$/ && !done { while ((getline line < nl) > 0) print line; done=1; inf=0 }
  END { if (!done) exit 3 }' $SP/Nikke.head.py > $SP/Nikke.headplus2.py || fail "awk 套用 2 行失敗"
echo "headplus2: lines=$(wc -l < $SP/Nikke.headplus2.py) (head=$(wc -l < $SP/Nikke.head.py)); sha256=$(sha256sum $SP/Nikke.headplus2.py | cut -d' ' -f1)" | tee -a $OUT
echo "diff head -> headplus2:" | tee -a $OUT; diff $SP/Nikke.head.py $SP/Nikke.headplus2.py | tee -a $OUT

# --- pre-commit status snapshot for later comparison
git status --short > $SP/status.precommit.txt

# --- G1
G1=$(git diff --cached --name-only)
echo "G1 git diff --cached --name-only (update-index 前，須為空): [$G1]" | tee -a $OUT
[ -z "$G1" ] || fail "G1 index 非空"

# --- G2
diff $SP/Nikke.headplus2.py "$WT" > $SP/g2.diff
cat > $SP/g2.expected <<'EOF'
36c36
< MissionSpeEndDate = datetime.date(2026,10,1)
---
> MissionSpeEndDate = datetime.date(2026,10,8)
42c42
< MissionSpeMissionRepeat = Pattern("1790416638956.png").similar(0.80)
---
> MissionSpeMissionRepeat = Pattern("1790941405289.png").similar(0.90)
EOF
echo "G2 diff(headplus2 vs 工作區):" | tee -a $OUT; cat $SP/g2.diff | tee -a $OUT
cmp -s $SP/g2.diff $SP/g2.expected && echo "G2 PASS: 恰好等於 2 處 WIP（:36 MissionSpeEndDate、:42 MissionSpeMissionRepeat）" | tee -a $OUT || fail "G2 差異不等於 2 處 WIP"

# --- G5
G5BLOB=$(git rev-parse HEAD:$REL)
echo "G5 update-index 前一刻 HEAD:Nikke.py blob=$G5BLOB (snapshot=$SNAP_BLOB, G4=$G4BLOB); HEAD now=$(git rev-parse HEAD)" | tee -a $OUT
[ "$G5BLOB" = "$SNAP_BLOB" ] && [ "$G5BLOB" = "$G4BLOB" ] && [ "$SNAP_BLOB" = "$G4BLOB" ] && echo "G5 PASS" | tee -a $OUT || fail "G5 blob 不一致"

# --- hash-object / update-index
NEWBLOB=$(git hash-object -w $SP/Nikke.headplus2.py)
MODE=$(git ls-tree HEAD -- $REL | cut -d' ' -f1)
echo "hash-object -w => $NEWBLOB; mode=$MODE" | tee -a $OUT
git update-index --cacheinfo $MODE,$NEWBLOB,$REL || fail "update-index 失敗"
STAGED=1

# --- G3
G3N=$(git diff --cached --name-only)
echo "G3 git diff --cached --name-only: [$G3N]" | tee -a $OUT
[ "$G3N" = "$REL" ] || fail "G3 cached 檔案清單不是只有 Nikke.py"
git diff --cached > $SP/g3.diff
echo "G3 git diff --cached 全文:" | tee -a $OUT; cat $SP/g3.diff | tee -a $OUT
ADD=$(grep -c '^+[^+]' $SP/g3.diff); DEL=$(grep -c '^-[^-]' $SP/g3.diff)
echo "G3 新增行=$ADD 刪除行=$DEL" | tee -a $OUT
[ "$ADD" = "2" ] && [ "$DEL" = "0" ] && echo "G3 PASS" | tee -a $OUT || fail "G3 cached diff 不是恰好 +2/-0"

# --- commit (NO trailing pathspec)
cat > $SP/o3-msg.txt <<'EOF'
nikke: FinishBattle 100 輪上限分支補診斷截圖 CapturePic（診斷-only，不改流程）

撞到 tmp>100 時，在 savelog(WhileForceBreak) 之前補一張 *_FinishBattleCap.png 到 0AutoLog\Detail\。
只新增 1 行指標註解 + 1 行 common.CapturePic；不改上限值、控制流程與回傳值，不判斷根因。
狀態：診斷已部署、尚未被真實上限觸發、截圖效果未驗證、根因未知。
Contract／Evidence：plans/nikke-finishbattle-cap-capturepic（workflow-backup）

Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>
EOF
git commit -F $SP/o3-msg.txt 2>&1 | tee -a $OUT
RC=${PIPESTATUS[0]}
echo "git commit exit=$RC" | tee -a $OUT
[ "$RC" = "0" ] || fail "commit 失敗"
NEW=$(git rev-parse HEAD)
echo "NEW COMMIT = $NEW" | tee -a $OUT

# ================= post-commit =================
{
echo "# O3 post-commit $(date '+%F %T')  NEW=$NEW"
echo "-- (0) parent / 他人並行"
PAR=$(git rev-parse $NEW^); echo "parent=$PAR  G4HEAD=$G4HEAD"
if [ "$PAR" = "$G4HEAD" ]; then echo "(0) parent == G4 HEAD，期間無他人並行 commit"; else echo "(0) parent != G4 HEAD；G4HEAD..parent 之間的 commit 與檔案："; git log --stat --format='COMMIT %h %s' $G4HEAD..$PAR; fi
echo "git diff --name-only $G4HEAD $NEW^  (須不含 Nikke.py): [$(git diff --name-only $G4HEAD $NEW^)]"
git diff --name-only $G4HEAD $NEW^ | grep -c 'Nikke.sikuli/Nikke.py' | sed 's/^/含 Nikke.py 的行數=/'
echo "-- (1) git show --stat"; git show --stat --format='%H %s' $NEW
echo "git show 新增/刪除行:"; git show --format= $NEW | grep '^[+-][^+-]'
git show --format= $NEW | grep '^+[^+]' | sed 's/^+//' > $SP/o3-added.txt
cmp $SP/o3-added.txt $SP/newlines.txt && echo "(1) commit 新增行與 O2 的 2 行逐字相同 (cmp 0)"
echo "-- (2) 工作區 vs 新 HEAD  git diff -U0 -- Nikke.py"; git diff -U0 -- $REL | tee $SP/post-diff.txt
echo "hunk 數=$(grep -c '^@@' $SP/post-diff.txt)"
diff <(grep '^[-+@]' $SP/post-diff.txt | grep -v '^\(---\|+++\)') <(sed -n '/^-- git diff -U0/,/^-- hunk count/p' $E/baseline-g4.txt | grep '^[-+@]' | grep -v '^\(---\|+++\|-- \)') && echo "(2) 與 G4 基線的 2 處 WIP hunk 逐字相同"
echo "工作區 Nikke.py sha256=$(sha256sum "$WT" | cut -d' ' -f1) (O2 後=6e30e842…3d31)"
echo "-- (3) git status --short vs 提交前"; git status --short > $SP/status.postcommit.txt
diff $SP/status.precommit.txt $SP/status.postcommit.txt && echo "(3) status --short 提交前後完全相同（Nikke.py 仍 M：WIP+我的 2 行與新 HEAD 之差 = 2 處 WIP）"
echo "-- (4) 未 push；ahead / ancestor"; git status -sb | head -1; git merge-base --is-ancestor $NEW HEAD && echo "(4) $NEW 在 HEAD 祖先鏈上"
git log --oneline -5
echo "-- (5) commit message"; git log -1 --format=%B $NEW
echo "-- cached 現況 (須空)"; echo "[$(git diff --cached --name-only)]"
} 2>&1 | tee $POST
