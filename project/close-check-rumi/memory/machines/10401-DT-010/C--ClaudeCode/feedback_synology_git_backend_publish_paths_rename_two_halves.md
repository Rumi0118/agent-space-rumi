---
name: feedback-synology-git-backend-publish-paths-rename-two-halves
description: "-Action move 後接 -Action publish -Paths 時，rename 的新舊兩個路徑必須放進同一次 -Paths；分開送會讓其中一半卡在 index 裡擋住下一次 pull --rebase"
metadata:
  node_type: memory
  type: feedback
  originSessionId: bb93bc9f-ec3d-44a8-9109-e38aae102dde
  modified: 2026-10-02T01:37:54.801Z
---

`synology-git-backend.ps1 -Action publish -Paths <逗號分隔清單>` 內部 `git add` 和 `git commit` 用的是**同一個** `-Paths` pathspec 去 scope（見 script 內 `Invoke-SSH -RemoteCmd "cd $RemoteRoot && git add -- $quotedPaths"` 與後面 `git commit -F $tmpRemote -- $quotedPaths`，兩處吃同一份 `$PathList`）。

**Why**：先前用 `-Action move -RemotePath <舊路徑> -To <新路徑>` 把一個 TODO 項目從 `items/` 搬到 `archive/`（只 stage，不 commit），之後 publish 時 `-Paths` 只給了新路徑（加上另一個無關檔案），結果 commit 只包到「新增新路徑」那一半，舊路徑的刪除仍留在 index 裡沒被這次 commit 收進去——下一步 `git pull --rebase origin` 直接失敗：「Your index contains uncommitted changes.」。想用 `-Paths <舊路徑>` 單獨補這一半又會踩另一個坑：那個路徑在磁碟上已經不存在、且已完全 staged，`git add` 對它沒有東西可加，直接報 `fatal: pathspec '...' did not match any files`（不是 no-op 成功）。

**How to apply**：
1. 用 `-Action move` 做完 rename 之後，若要用 `-Paths` 精準 scope 這次 commit，理論上該把**舊路徑和新路徑都塞進同一次 `-Action publish -Paths "舊路徑,新路徑,..."`**；但 2026-10-02 實測發現這個做法**常常行不通**：`git mv` 把整個舊資料夾淨空後，舊路徑（不管是資料夾本身、還是資料夾底下的個別檔案路徑）對 `git add --` 而言已經「磁碟上完全不存在」，git 在做 pathspec 比對前會先嘗試開啟其父目錄，開不到就直接 `fatal: pathspec '...' did not match any files`——即使那個檔案在 index 裡其實已經正確 staged 成 deletion、理論上該是 no-op 也一樣失敗。也就是說只要新舊路徑放同一次 `-Paths`，這次 `publish` 從 `git add` 那步就整個失敗，根本到不了 `git commit`。
2. 實測可行的補救（二選一，不是本篇舊版寫的「必須同一次塞齊」）：
   - **(a) 新路徑那半先正常 publish**（`-Paths` 只放新路徑底下的實際檔案，例如 `新資料夾/item.md`、`新資料夾/execution/.gitkeep`），拿到一個乾淨 commit；再用完全不帶 `-Paths` 的 `-Action publish`（退回 script 文件化的 `git add -A` fallback，不受「父目錄不存在」限制）把殘留的舊路徑 staged deletion 收掉。
   - **(b) 直接 ssh 補 commit**：先 `-Action status`（或直接 `ssh ... git status --porcelain`）確認殘留的只有這個 rename 的舊路徑 deletion、沒有夾帶其他人的變更，再用 `ssh ... "cd <RemoteRoot> && git commit -m '...' && git pull --rebase origin && git push origin HEAD"` 直接補這個乾淨的 commit。2026-10-02 這次就是用這個方式成功收尾（`project-running-maintain` 的 `todo-scope-triage-three-tier-reconciliation` → `done-` 資料夾重新命名）。
3. 相關但不重疊的既有記憶：[[feedback_synology_git_backend_publish_paths_no_recursive_glob]]（目錄尾斜線不遞迴）、[[feedback_git_publish_requires_paths_scope]]（要先 status 再帶 -Paths，避免夾帶別人變更）——本篇補的是 rename 場景下 add+commit 共用同一份 pathspec 的坑，前兩篇沒提到。
