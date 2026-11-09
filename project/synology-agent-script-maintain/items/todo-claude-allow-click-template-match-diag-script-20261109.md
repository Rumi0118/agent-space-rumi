# claude-allow-click：把「截圖→逐張樣板比對信心值」做成固定 diag 腳本

> 來源：2026-11-09 /close-check-rumi 步驟 1（close-session-check Intent 2，Session 收尾要求第 1 條：不需 LLM 介入的固定動作立刻記成待辦）。本筆只記錄該動作存在，動手實作仍需使用者另外裁示。

## 現象

每次 Claude desktop 改版、claude-allow-click 不點擊時（v1.2.0、v1.3.0、v1.5.0～v1.10.0、2026-11-09 v7 共 9 次以上），session 都要手寫同一段 Python：

1. `pyautogui.screenshot()` 全螢幕截圖，轉 BGR；
2. 對 `assets/*.png` 每張樣板跑 `cv2.matchTemplate(..., TM_CCOEFF_NORMED)`，取 `minMaxLoc` 最高值與位置；
3. 可連續 N 秒每秒取一張，保留每張樣板的最高分；
4. 開不了的樣板（例如 2026-11-09 發現的壞檔 `allow_once_v5.png`）印 `BROKEN` 跳過。

這段邏輯完全不需要 LLM 判斷，輸出是固定格式的「信心值 位置 檔名」表。2026-11-09 的版本已封存在 `agent-space-rumi/archived/claude-allow-click-v7-20261109-archived-20261109.tar.gz` 的 `diag/diag.py`。

```reverify
check: git -C C:/Users/Synology/.claude/agent-knowledge ls-files utils/claude-allow-click/diag.py utils/claude-allow-click/script/diag.py
still-true-if: empty
```

## 為什麼 agent 不能直接處理

claude-allow-click 位於 agent-knowledge repo 的 `utils/`，有 CHANGELOG，新增腳本屬資產內容變更，要走 /asset-set + /execute-division；而且收尾流程中沒有人能裁示要不要做、腳本放哪裡（`utils/claude-allow-click/diag.py` 或併入 synology-agent-script 的 action）。

## 建議下一步

1. 使用者裁示放置位置（建議 `utils/claude-allow-click/diag.py`，與 main.py 共用 requirements；依賴 opencv-python-headless、pyautogui、pillow）。
2. 以封存檔中的 `diag/diag.py` 為起點，參數：`<秒數>`、`--assets <dir>`、`--crop x1,y1,x2,y2 --out <png>`（順便涵蓋「從截圖裁新樣板」這一步）。
3. 走 /asset-set + /execute-division 發布，CHANGELOG 加一版；之後 session 遇到不點擊時直接跑腳本、只讀結果表。
