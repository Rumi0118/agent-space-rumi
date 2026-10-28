# synocam 第 3 階段 project-run 的本機暫存目錄 C:\AI_cowork\tmp-pr 未上遠端、agent-workspace round-20261027a 內殘留未追蹤 ci.pid

## 現象
- 本機 `C:\AI_cowork\tmp-pr\`（非 git repo）存放本次 project-run 的工作檔：`sgb.sh`、`adv.py`、`patch5.py`、`rec.ps1`、`check_process_rc.py`、`in\RESUME.md`、`mirror\`、`rcout\`、`attr48.md`；這些檔案在遠端沒有副本。其中 `check_process_rc.py` 與 `rcout\` 是 rc-scripts 流程檢查與真實匯出執行輸出的來源，`attr48.md` 是第 48 輪失敗歸因。
- `attr50.md`、`attr51.md`（第 50、51 輪歸因）尚未寫出。
- NAS 的 agent-workspace `synocam/synocam-web-ui-autotest/runtime/round-20261027a/` 目錄下有一個未追蹤的 `ci.pid`（殘留的程序編號檔，內容已過期），其餘該目錄內容已 commit 並 push。

```reverify
manual: tmp-pr 是本機 Windows 路徑，NAS 白名單指令無法重驗；ci.pid 是否仍存在需另外 ssh 檢查
```

## 為什麼 agent 不能直接處理
- tmp-pr 的檔案有些要併入專案才有意義（`rc_check_*.py` 的自測腳本已在專案 `script/`，但 `check_process_rc.py`、`rcout\` 屬於分支驗收證據），歸屬位置要等 project-run 繼續跑到 Execute／Handoff 才決定；現在直接刪會失去證據，直接上傳會把半成品放進 agent-workspace。
- `ci.pid` 是否能刪，取決於該輪 CI 程序是否已結束；收尾當下無法保證沒有別的 session 在用，依規則視為可能還在寫，不碰。

## 建議下一步
1. 繼續 project-run 時，把需要留存的 tmp-pr 檔案放進 item 資料夾（`items/todo-phase3-fix-failing/`）後 publish，其餘用 `archive-move` 封存。
2. 先 `ssh rumi725p.synology.me 'ps -p $(cat /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261027a/ci.pid)'` 確認程序已結束，再刪除 `ci.pid`。
3. 補寫 `attr50.md`、`attr51.md`。
