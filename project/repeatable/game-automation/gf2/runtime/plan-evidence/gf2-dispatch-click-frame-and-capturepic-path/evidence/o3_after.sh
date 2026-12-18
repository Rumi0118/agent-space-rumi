# usage: bash o3_after.sh <Bahamut|Ankulua>
# Post-edit checks for O3 (one file). before-snapshot is in the scratchpad.
N="$1"
SP="<USER-HOME>/AppData/Local/Temp/claude/C--ClaudeCode/8f9207fe-4cbc-4a32-8223-61a6122947a7/scratchpad"
EV="<LEGACY-BACKUP-REPO>/plans/gf2-dispatch-click-frame-and-capturepic-path/evidence"
R="<DROPBOX-ROOT>/Game"
F="$R/Sikulix.dota.v1.4/Sikulix-new/$N.sikuli/$N.py"
G="git --git-dir=<GIT-DATA-ROOT>/game-automation.git --work-tree=$R"
echo "## O3 post-edit checks: $N  ($(date))"
echo "## (1) diff before after"
diff "$SP/$N.before.py" "$F"; echo "diff exit=$? (1 = differences)"
echo "-- diff in normal 'c' form must be exactly one line: 29c29"
echo "## (2) Jython compile (before / after / negative control)"
awk 'NR==29{print "          x = 1"} {print}' "$F" > "$SP/$N.badindent.py"
for t in "before:$SP/$N.before.py" "after:$F" "negative-control (bad indent inserted at line 29):$SP/$N.badindent.py"; do
  echo "--- ${t%%:*}"
  java -cp 'D:\Tools\sikulixide-2.0.5.jar' org.python.util.jython "$EV/jy_compile.py" "${t#*:}" 2>&1 | tail -6
done
echo "## (3) bytes"
echo "before: CR=$(tr -cd '\r' < "$SP/$N.before.py" | wc -c) LF=$(tr -cd '\n' < "$SP/$N.before.py" | wc -c) TAB=$(tr -cd '\t' < "$SP/$N.before.py" | wc -c)"
echo "after : CR=$(tr -cd '\r' < "$F" | wc -c) LF=$(tr -cd '\n' < "$F" | wc -c) TAB=$(tr -cd '\t' < "$F" | wc -c)"
sha256sum "$SP/$N.before.py" "$F"
awk 'NR==29{match($0,/^ */); print "line 29 leading_spaces="RLENGTH; print $0}' "$F"
echo "## (4) path expression test (Jython, real LogPath string)"
java -cp 'D:\Tools\sikulixide-2.0.5.jar' org.python.util.jython "$EV/jy_pathexpr.py" 2>&1
echo "## (5) git status --short -- Bahamut.sikuli Ankulua.sikuli (after edit)"
$G status --short -- Sikulix.dota.v1.4/Sikulix-new/Bahamut.sikuli Sikulix.dota.v1.4/Sikulix-new/Ankulua.sikuli
echo "(end)"
echo "## git diff -U0 of $N"
$G diff -U0 -- "Sikulix.dota.v1.4/Sikulix-new/$N.sikuli/$N.py" 2>/dev/null
