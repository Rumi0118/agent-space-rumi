# 記錄 spec-gate 輸出時沒有把結束碼寫進輸出檔

## 觀察到的現象

fetch-upstream-ref 項的 `/gate-qa` note：修復後那次 `/sgb-spec-gate` 的輸出檔沒有 `exit` 行（基準檔有），結束碼只靠 item 內文的記載。

## 讓問題不再出現的方向

- 記錄用的步驟（或 `check-sgb-spec.ps1` 自己）固定在輸出末尾印結束碼，讓基準與修復後兩份記錄可逐行比對。

