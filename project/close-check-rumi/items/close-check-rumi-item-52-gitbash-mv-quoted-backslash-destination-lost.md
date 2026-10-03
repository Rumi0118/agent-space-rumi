# git-bash 下 mv 到雙引號+結尾反斜線路徑，來源消失但目的地找不到檔案

## 現象

2026-10-03 本輪 `/close-check-rumi` 步驟 1 執行時，對一個已確認零增量價值的 plan-mode
殘留檔 `~/.claude/plans/temporal-munching-wind.md`（原本要 `rm -rf` 清除，被
permission-lifecycle hook 攔截，依疊加規則 4 改用 `mv` 搬到
`C:\ClaudeCode\tmp\.trash\20261003\`）執行搬移後：

- 來源檔案確實消失（`ls ~/.claude/plans/` 不再出現該檔案）。
- 但對 `C:\ClaudeCode`、`C:\Users\User\.claude` 兩棵樹做全盤 `find` 搜尋，都找不到
  這個檔案的真正落點——目的地資料夾裡沒有、也沒有出現在其他任何路徑下。

初步判斷：這次 `mv` 指令目的地路徑是雙引號字串、結尾又緊貼反斜線（例如
`"C:\ClaudeCode\tmp\.trash\20261003\"`），懷疑 MSYS/git-bash 對「雙引號內反斜線＋
結尾反斜線貼右引號」這個組合的路徑轉譯處理不穩定（反斜線可能被誤判為跳脫右引號，導致
實際參數與預期不同）。

## 為什麼我沒有能力直接處理

這是一次性、無法重現的環境行為（已經找不到檔案本身可供復現測試），且需要對 git-bash/
MSYS 路徑轉譯規則做底層排查才能確認真正成因（究竟是反斜線跳脫問題、是 mv 本身把目的地
解析成了其他字串、還是別的因素），不是靠當下這次搬移操作本身能查明或修正的事，需要後續
另外用受控環境重現測試才能定案根因。

## 目前處置

本次內容是已確認零增量價值的重複檔案（與既有已發布項目內容完全重複），所以即使檔案
下落不明也沒有實質資料損失；本輪僅記錄現象，未再花時間追查真正落點。

往後任何 `mv`/`cp` 搬移到 Windows 路徑、且內容具唯一性（非確認重複內容）時，建議一律
改用 forward-slash 路徑（例如 `/c/ClaudeCode/tmp/.trash/20261003/`），目的地不要留結尾
反斜線，且搬移後立即 `test -f`/`ls` 核對目的地確實存在該檔案，不能只看來源消失就當作
搬移成功。

## 建議下一步

使用者或後續 session 若有餘裕，可用一個內容無關緊要的測試檔案，刻意重現「雙引號+結尾
反斜線」這個路徑組合的 `mv`，確認是否真的是 MSYS 路徑轉譯問題；若確認屬實，建議把這個
坑記錄進 wiki 或對應 script 的已知限制說明，避免未來遇到唯一性內容時才發現搬移失敗。

## 相關項目

與既有 [[close-check-rumi-item-32-syncstatus-ignorepatterns-msys-flaky]]（PowerShell 透過
git-bash 呼叫時 MSYS 路徑轉譯不穩定）、個人記憶
`feedback_synology_git_backend_msys_path_mangling_false_success`（ssh wrapper 呼叫情境下的
同類風險）同屬「git-bash/MSYS 對 Windows 路徑（尤其雙引號/反斜線）處理不穩定」這一類
風險，但這次是本機原生 `mv`，不是透過 ssh wrapper 呼叫，是這類風險目前已知的第三個
獨立發生場景。
