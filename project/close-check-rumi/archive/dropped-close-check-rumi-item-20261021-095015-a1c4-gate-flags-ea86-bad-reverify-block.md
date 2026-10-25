# 閘門報出既有 item ea86 的 reverify block 不合法

## 現象
本輪 /close-check-rumi 步驟 5 跑 `check_block.py`（對象 `items` 目錄）：`enforced=9 fail=1 skipped=46`，唯一 FAIL 是 [[merged-close-check-rumi-item-20261021-020350-ea86-aw-synocam-wip-and-local-aw-clone-diverged]]，原因 `BAD-BLOCK command not allowed`：它的 `check:` 用了不在白名單的 `powershell`，且引用另一台機器的路徑（`C:/Users/User/...`）。`reverify.py` 對它也只回 `ERROR`，所以永遠不會被重驗。

```reverify
manual: rerun check_block.py on the items directory; the item passes when the ea86 row is OK
```

## 為什麼 agent 不能直接處理
ea86 是其他 session 寫的，原文不改；而且該項描述的現象（本機 agent-workspace clone 分歧、synocam WIP）本身仍待使用者裁示，不能因為改了 block 就當作已處理。

## 建議下一步
- 由寫 ea86 的一方（或使用者確認後）在 ea86 檔尾追加一個合法的 reverify block（不改原文），例如針對 NAS-only 的檢查寫 `manual:`。
- 追加後重跑 `check_block.py`，確認 exit 0。

## 2026-10-25 /auto-project-run 判定：dropped（前提已不成立）

gate 標出的是 ea86 的 reverify block 不合法；ea86 本輪（2026-10-25）已併入 d3f1 封存為 merged-，不再被重驗掃描，問題隨之消失。
