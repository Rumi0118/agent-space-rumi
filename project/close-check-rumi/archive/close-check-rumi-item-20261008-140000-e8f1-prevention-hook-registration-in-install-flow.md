# close-check-rumi-item-20261008-140000-e8f1：【預防方向】已部署的 hook 必須由 install 流程註冊，不能靠手動

## 現象

`/space-install` 只部署檔案（junction／command），不改 `settings.json`；permission-lifecycle 的 PreToolUse `hook-pretooluse-block.ps1` 在本機一直沒註冊，`execution-log.jsonl` 停寫、`analyze` 資料停在 2026-09-30。使用者指出：不能只修自己這台，還有另外三台 PC，日後還會增加。

## 預防方向

- 把 hook 註冊做成 install 流程的一部分：`install/manifest/hooks-to-ensure.json` 列出要註冊的 hook（event、matcher、script 相對於 HomeRoot 的子路徑），`install/script/ensure-hooks.ps1` 冪等註冊進 user-wide `settings.json`，絕對路徑由各機 HomeRoot 現算；`bootstrap-install.ps1` 最後一步呼叫，`/space-verify` 以 `-Check` 唯讀回報。
- 偵測「已註冊」以相對尾段、不分大小寫與斜線方向比對，避免已用別種寫法註冊的機器被重複註冊（QA Major-1）。
- 日後新增要全機部署的 hook，只需在 `hooks-to-ensure.json` 加一筆，各機 pull 後重跑 `/space-install` 即收斂。

## 結果

- 落地 commit：544a4b2、5d471a1、e61d9d1（install/）；自測 `install/tests/ensure-hooks.tests.ps1` 12 項 PASS；qa-coverage-verifier 於真實 settings.json 副本驗證，Major-1 已修並以自測覆蓋。
- 本機已套用：PreToolUse `hook-pretooluse-block.ps1` 已註冊（備份 `settings.json.bak-ensure-hooks-*`），需重開 session 生效。
- 其他三台 PC：pull 後各自重跑 `/space-install` 即可；未在其他機器實測。
- 順帶：c9d4（space-install 文件的腳本路徑）已由 673aa4a 修正，確認現行文件指向 `skills/permission-lifecycle/script/`，併案結案。
