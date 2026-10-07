# done：publish 大批 -Paths（約 70 個以上）撞 Windows 命令列長度上限

## Contract
- 範圍：`synology-git-backend.ps1` 的 `Invoke-PublishCore`（classify / git add / git commit）。
- 驗收：(1) 120 個 -Paths 的 publish 不再出現 "filename or extension is too long"；(2) 120 檔全數進 commit；(3) 既有 backend 測試不退步；(4) 版本三處一致 v2.14.1。

## Plan / 路徑
輕量路徑 Tier 2。classify、add 分批（`Split-PathChunks`，classify 3500 / add 6000 估算字元，ssh 實測約 8K 起壞）；commit pathspec 過長時改 scp 檔案 + `--pathspec-from-file`。

## QA
1. PASS：新測試 `tests/publish-many-paths.tests.ps1`（120 路徑）修改前 RED（too long）、修改後 PASS。
2. PASS：同測試驗證遠端 HEAD 含 120 檔。
3. PASS：其餘 backend tests 與 tests/self 全部 exit 0。
4. PASS：header / describe / SKILL.md / README 皆 v2.14.1。
