---
status: todo
original_date: 2026-10-23
source: /project-run 2026-10-23 todo-state-table-header-count-not-maintained-20261022 gate qa round 3 note
---

# item 的「本次補登的待辦」清單與 S-final 的 criterion 14 檔案清單不一致

gate qa 第 3 輪 note（不影響結果）：count-header item 的 `## 本次補登的待辦` 列了 `todo-sgb-publish-stale-head-deletes-peer-files-20261022`，但這份檔案是在 S-final 4ebc6ca 之後才加進去（2460484、90c923c），criterion 14 對 S-final 的檔案清單因此看不到它；在 S HEAD 是存在的，所以不是殘留。
處理方向：以後 item 的補登清單要在 S-final 之後新增檔案時，同步註明新增的 commit，讓 criterion 對照能一次看懂。
