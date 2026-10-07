# item 78：`/close-check-rumi` 步驟 2 同步 agent-workspace 時，跨 repo 的 inbox 檔案去向不明，本輪留著未動；synocam 執行資料已依 command 文字 commit

來源：`/close-check-rumi` 2026-10-07 步驟 2。延續 [[close-check-rumi-item-77-close-check-commit-concurrent-wip-conflicts-with-item-75]]、[[close-check-rumi-item-75-agent-workspace-nas-tree-fourth-concurrent-wip-and-head-diverged]]。

## 現象

- `agent-workspace` NAS 工作樹有 3 筆未提交異動：2 筆 `synocam/synocam-web-ui-autotest/runtime/items/test_0023-*.md` 為修改，1 筆 `00-SNQ-wiki/inbox/session-20261001-close-check-rumi-6step-sync-verify.md` 為未追蹤。
- 同一個檔名在 `agent-knowledge` NAS 工作樹是「已追蹤但被刪除」（` D`），上次提交為 `dc0ce5f`（wiki-save）。也就是這個檔案像是被從 knowledge 搬到 workspace 的工作樹，但兩邊都沒提交。
- 本輪依 command 文字 commit 了前兩筆 synocam 執行資料（`28b342e`，已 push；與 item 77 同樣的作法），並順手讓 NAS 工作樹從「ahead 1 / behind 1」的重複 commit 狀態回到與上游一致。
- inbox 這一筆（workspace 未追蹤＋knowledge 被刪除）本輪**沒有** commit。

## 為什麼 agent 不能直接處理

- 這個檔案屬於哪個 repo 無法確認：commit workspace 的未追蹤檔會在 workspace 新增 wiki inbox 內容，commit knowledge 的刪除會移除 knowledge 的檔案，兩者任一個做錯都會讓 wiki 內容跑到錯的 repo 或遺失單邊。
- 這需要知道是哪個 session 為何搬動它。

## 建議下一步

1. 先確認該檔案原本應在 `agent-knowledge`（wiki 本體）還是 `agent-workspace`；若在 knowledge，把 workspace 這份複本刪掉並還原 knowledge 的刪除（`git checkout -- <path>`）。
2. 若確定要搬到 workspace，兩邊各 commit 一次（knowledge 的刪除＋workspace 的新增）。
3. 之後 command 步驟 2 對「跨 repo 搬移到一半」的情況要有明確規則，與 item 77 一併裁定。
