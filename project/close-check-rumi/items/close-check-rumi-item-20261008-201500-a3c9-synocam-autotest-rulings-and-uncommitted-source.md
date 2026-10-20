# synocam-web-ui-autotest：需日後裁示的產品問題歸屬與未提交 source 變更

## 現象
1. run19（targeted 0049/0055/0057/0058/0061，`/home/jenkins/SynoCam/CIENVS/logs/synocam-web-ui-autotest/basic_20261008-1851`）在嚴格斷言下：BC800Z 0049（回 500 非 400）、0061（debug.log 無 reindex 完成訊息）FAIL；FC600 0061 連線中斷 ERROR、0058 FAIL（`/mnt/SD0/core-nvtd`）；DC400 0058 ERROR（enable_debug_mode 後 telnet/ssh port 未開）。BC500 5/5 OK；0055/0057 四台皆未失敗。
2. test_0031 的重寫（2 秒間隔、allow-list 前置條件）是否保留，尚未經用戶確認，審計記於 agent-workspace `synocam/synocam-web-ui-autotest/runtime/items/test_0031-2026-0916-...md`。
3. source repo `/home/jenkins/SynoCam/source/synocam-web-ui-autotest`（test_camera.py、config.py）有未提交變更，備份 `/tmp/test_camera.py.before_revert_loosen`、`/tmp/test_camera.py.before_profile_fix`。
4. 本機 `C:\AI_cowork\tmp_items` 為用戶自建暫存，待用戶刪除。
- 重驗方式：`ls` 上述 log 目錄與 item 檔；`git -C /home/jenkins/SynoCam/source/synocam-web-ui-autotest status --short`。

## 為什麼 agent 不能直接處理
- 1：是否歸為產品問題（比照 CAM-1963）屬價值裁示；放寬斷言已被用戶明確禁止（claude-fail-count scope-confirmation-before-action）。
- 2：涉及測項涵蓋範圍取捨，須用戶決定。
- 3：公司規定 AI 禁止 commit synocam source repos。
- 4：用戶自建、非本 session 產物。

## 建議下一步
1. 下個 session 對 BC800Z 0049/0061、FC600 0058、DC400 0058 逐項抓機器端證據（回應內容、debug.log、core 檔），確認為產品問題後開 workplus issue，測項維持嚴格。
2. 以 0031 審計註記為準與用戶確認間隔／allow-list 取捨。
3. 用戶自行 commit source 變更後，再發完整四台 SynoCI run 驗證。
4. 用戶刪除 `C:\AI_cowork\tmp_items`。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: command not allowed
```
