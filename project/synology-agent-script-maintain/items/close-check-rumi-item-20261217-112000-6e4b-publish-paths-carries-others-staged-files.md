# synology-git-backend `publish -Paths` 只限定 `git add`，會把他 session 已 staged 的檔案一起 commit

來源：/close-check-rumi 收尾（2026-12-17，主機 10202-DT-005）。歸屬：本專案（要修改的對象是 `skill/synology-git-backend` 的 `publish` action，歸 synology-agent-script-maintain 維護；出處：本專案 `README.md` 範圍）。

## 現象

```reverify
manual: 到 agent-workspace 的 NAS 工作樹，commit 0d538a229 的檔案清單（git show --stat 0d538a229）若仍含 srm/vpn-plus-server-upgrade-test 兩檔，代表事實成立；要判斷「publish 已修好」須在 NAS 工作樹先 git add 一個無關檔、再用 publish -Paths 發布另一檔，看 commit 是否只含 -Paths 指定的檔
```

2026-12-17 發布 DP 6.3.3 的 `release/DP_6-3-3/` 檔案時，用 `synology-git-backend.ps1 -Action publish -Paths <release 下的檔>`。產生的 commit `0d538a229` 除了指定的檔案，還帶進另一個 session 已 `git add` 但尚未 commit 的兩個檔：`srm/vpn-plus-server-upgrade-test/items/todo-server-enable-protocols.md` 與 `srm/vpn-plus-server-upgrade-test/scripts/vpnplus_s2s.py`。`-Paths` 只決定哪些檔被 `git add`，commit 本身取走整個 index。

兩個檔案內容完整，且已進上游，沒有遺失；問題只是它們被掛在一個訊息講 DP 6.3.3 的 commit 上，原 session 之後 commit 時會發現它們已被發布。

## 為什麼 agent 不能直接處理

要修的是 `publish` action 的行為（例如 commit 前改成只提交 `-Paths` 的路徑），這是改工具而不是處理本次資料；工具的行為規格在 `Synology-git-backend-SPEC.md`，改它要照該 SPEC 的修改流程，不是收尾流程能順手做的。

## 建議下一步

1. 先確認 SPEC 對 `publish -Paths` 的描述是否寫明「只提交指定路徑」；若有，這是實作與 SPEC 不符的 bug，修成 `git commit -- <paths>`（pathspec commit）並加一個 tests：先 stage 一個無關檔再 publish 另一檔，commit 只能含後者。
2. 若 SPEC 沒寫，先在 SPEC 補一句行為再修。
3. 修好後用上述情境重跑，證明無關的 staged 檔不再被帶走。
