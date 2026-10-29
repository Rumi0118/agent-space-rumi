---
name: feedback-synology-git-backend-publish-staged-pickup
description: synology-git-backend publish 會把 remote 端所有 staged 變更帶進 commit，不只是 push-files 送上的檔案
metadata: 
  node_type: memory
  type: feedback
  originSessionId: de978b61-6eae-4ffa-abbc-caf3be7f548f
  modified: 2026-10-27T04:16:03.616Z
---

`synology-git-backend.ps1 -Action publish` は内部で `git add -A && git commit && git push` を実行するため、push-files で送ったファイル以外にも **remote 端で既に staged されていた変更が全て同じ commit に含まれる**。同じ問題が **直接 SSH で `git commit` を叩く手動 workflow** でも起きる——commit は index 全体を対象にするため、`git add -u <paths>` で自分の分だけ add しても、以前から staged されていた別の変更を巻き込む。

**Why:** 2026-08-04 commit `beeefb7` で発生——README.md と SKILL.md の 2 ファイルだけを push-files で送ったつもりが、remote に事前 staged されていた `02-project/synocam-dc400-release/` → `02-project/synocam-web-ui-autotest-dc400/` の 21 ファイルリネームが同じ commit に含まれた。2026-08-08 に再発——asset-todo 経由の TODO 追加で `03-skills/tools/ask-gemini/` の 5 ファイル削除が巻き込まれた（ユーザーから 3 回目の指摘：「你辦得到、可是每次都不記得」）。2026-08-13 に **4 回目再発**——asset-set v0.7.1 の commit `8d363f3` に、remote に staged されていた `03-skills/docs/synology-slides-builder/` の 6 ファイル変更が巻き込まれた。手動 SSH `git commit` workflow でも同じ pattern が発動する（publish action だけの問題ではない）。ユーザー選択は soft path「memory 更新のみ、次回 status 先確認」——次回 5 回目があれば PreToolUse hook 化まで escalate。

**How to apply（操作規則、observation ではない）:**

1. `synology-git-backend.ps1 -Action publish` を直接呼ぶときは **必ず `-Paths "file1,file2"` を渡す**（カンマ区切り単一 string、配列ではない）。今回動かしたファイルだけを列挙する。
2. `-Paths` を省略できるのは、remote が完全 clean と `status` で確認済み、かつ意図的に「今の index 全部をこの commit に含めたい」場合だけ。
3. **commit 直前（publish action か直接 SSH `git commit` か問わず）に必ず `git status --porcelain` を実行**して remote の staged / unstaged 変更を確認する。予期しない項目があれば scope を絞る（`-Paths` / `git reset` で不要分を unstage）か、ユーザーに報告して判断を仰ぐ——黙って巻き込まない。
4. `asset-todo.ps1` は内部で `-Paths` を渡さないため常に `git add -A` fallback になる。これは asset-todo 側の bug で別途 TODO 化済み（2026-08-08 commit `94a7ecd`）；それまでは asset-todo 実行前に必ず `status` で clean を確認する。
6. 2026-10-27 **5 回目再発**（agent-workspace commit `6b8e947d`）：`-Paths` を渡さず publish した結果、`git reset` で unstage 済みの他 session の新規 item と **untracked** の prl-run.log 16 個まで含まれた（`git add -A` は untracked も拾う：unstage だけでは防げない）。唯一の防御は `-Paths`。約束どおり hook 化（publish 呼び出しに `-Paths` が無ければ拒否）を item 化して escalate する。
5. 直接 SSH `git commit` workflow でも同じ——`git add -u <path>` で自分の分だけ add しても commit は index 全体を対象にするから無効。commit 前に `git status --porcelain` 必須、または `git commit -- <explicit paths>` で pathspec を渡す。
