# item 56：`agent-framework` 的 `wiki-ingest`／`wiki-lint` 兩個 skill 已落地但從未登記進 `manifest/install-items.json`，完全未部署

## 來源

`/close-check-rumi` 本輪（2026-10-04）步驟 3（`/framework-verify`）執行完畢後，依步驟文字本身
附帶的補充提示（「任何新遷入 agent-framework 的 skill/command，若忘記在 manifest 補上對應項目，
本步驟的部署層檢查永遠不會涵蓋到它」——該提示本身即引用 item 38 作為已知先例）主動核對 manifest
以外的 `skills/` 目錄內容時發現。

## 現象

`git log --oneline -- skills/wiki-ingest skills/wiki-lint` 顯示兩者與 `wiki-save` 於同一個
commit `442641e`（"land wiki-ingest, wiki-lint, wiki-save skills into agent-framework/skills/"）
一起落地進 `agent-framework` repo。但 `skills/framework-lifecycle/manifest/install-items.json`
目前只登記了 `wiki-save`（`type: skill`）與 `wiki-save-command`（`type: command`）兩個項目，
`wiki-ingest`、`wiki-lint` 完全沒有對應的 manifest 項目。

實測核對部署現況：
- `~/.claude/skills/` 底下只有 `wiki-save` 一個 junction 指向
  `agent-framework/skills/wiki-save`，沒有 `wiki-ingest`、`wiki-lint` 的 junction。
- `agent-framework/commands/` 底下只有 `wiki-save.md`，没有 `wiki-ingest.md`／`wiki-lint.md`
  這兩個 skill 各自的 README 內容本身也提到「觸發方式是使用者手動下指令才批次跑一輪」
  （`wiki-ingest/README.md`），顯示設計上確實預期要有對應的可呼叫 command，而非只讀資產。

因為從未登記進 manifest，`/framework-verify` 的部署層檢查（本輪 21/21 項目全數 `OK`）天生就
不會涵蓋到這兩個 skill——不是「部署異常」而是「從未被檢查過」，這正是 item 38（`close-session-check`
三 repo 拆分後漏登記 manifest）同一種失敗模式的第二個實例。

## 為什麼 agent 不能直接處理

1. `manifest/install-items.json` 是 `agent-framework` 的共用治理檔案，修改它（新增項目、決定
   `deploy_target` 路徑、是否需要同時新增 `commands/wiki-ingest.md`／`wiki-lint.md` 這類尚不
   存在的 command 檔案）屬於 `[[project-run]]` 第 6 節定義的「affects shared governance files」
   情境，需要使用者裁示後才能動手，不是單一 session 能自行決定並生效的事。
2. 兩個 skill 目前完全沒有對應的 command 檔案（`wiki-save` 有 `commands/wiki-save.md`，
   `wiki-ingest`／`wiki-lint` 沒有對應物）——是否要新增 command、command 的觸發文字要寫什麼，
   需要先確認這兩個 skill 原本設計上是否預期要有獨立的呼叫入口，還是打算被其他既有 command
   （例如 `/close-check-rumi` 自己）內部引用而不需要獨立 command，這是設計層級的問題，agent
   不應自行假設。
3. 不確定這個落地本身是否完整（例如 `wiki-lint/KNOWLEDGE.md` 這類額外檔案是否也該納入
   `source_subpath` 範圍），貿然新增 manifest 項目可能把不完整的落地狀態直接鎖進部署流程。

## 建議下一步

1. 使用者裁示 `wiki-ingest`、`wiki-lint` 是否仍是現役設計（而非 `442641e` 當時的未完成實驗性
   落地）；若仍要用，確認是否需要補上獨立的 `commands/wiki-ingest.md`／`wiki-lint.md`。
2. 裁示後，依 item 38 已驗證過的修復模式（新增 manifest 項目 + 若有新 command 檔案一併加入 +
   `/framework-install` 建立對應 junction/檔案 + 下一輪 `/framework-verify` 獨立驗證）補齊，
   比照 `[[close-check-rumi-item-38-close-session-check-manifest-gap]]` 的既有修復軌跡即可，
   不需要重新設計修復方式。
3. 在裁示之前，`/framework-verify` 的部署層檢查會持續不涵蓋這兩個 skill，屬預期中的已知缺口，
   非本輪新增的異常；後續每輪 `/close-check-rumi` 跑到步驟 3 時都會是同一個已知、僅待人工裁示
   的缺口，無需重新從頭分析根因。
