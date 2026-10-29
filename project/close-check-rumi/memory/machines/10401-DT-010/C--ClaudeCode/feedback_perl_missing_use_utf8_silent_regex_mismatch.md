---
name: feedback-perl-missing-use-utf8-silent-regex-mismatch
description: Perl script 讀 UTF-8 檔案做 CJK 字面比對/替換，若 script 本身沒加 use utf8 會靜默不 match，無任何錯誤訊息
metadata:
  node_type: memory
  type: feedback
  originSessionId: 3083a650-11ee-4c21-a8c8-3f1bc64aab31
  modified: 2026-10-02T02:27:37.038Z
---

寫一支 Perl script 用 `open($fh, '<:encoding(UTF-8)', $file)` 讀檔，檔案內容會被解碼成 Unicode codepoint 字串；但若 script 原始碼本身沒有 `use utf8;`，script 檔案裡字面寫的 CJK 字元（例如 `掃描）`）會被 Perl 當成**未解碼的 UTF-8 位元組序列**處理，跟已解碼的 codepoint 字串比對時結構不同，`index()`／正則都會比對失敗——而且不會丟任何錯誤或警告，程式正常跑完、印出預期的 "done"／"no-change"，只是邏輯分支悄悄從未進入。

**Why**：2026-10-02 在 `synology-agent-script-maintain` 的 STATE.md 加一行 CJK 註記，先後用正則替換、再改用 `substr` 插入都失敗，`git commit` 回報 "nothing to commit"。直接在 shell 用 `perl -C -Mutf8 -ne '...'` 做同樣比對卻能 MATCH 成功——兩者唯一差異就是後者用 `-Mutf8`（等同 `use utf8;`）把 inline 字面常數正確解碼，而寫成檔案的 script 漏了這行。加上 `use utf8;` 後同一套邏輯立刻正常運作。

**How to apply**：
1. 任何要寫入檔案、且原始碼裡含有 CJK 或其他非 ASCII 字面字串的 Perl script，一律在 `use strict; use warnings;` 之後補一行 `use utf8;`。
2. 若已經寫好的 script 比對/替換對 CJK 內容悄悄沒反應（跑完無錯誤但邏輯分支像是沒進去），`use utf8;` 遺漏是優先懷疑對象，比懷疑正則本身寫錯或檔案編碼有問題更該先排除。
3. 可用 `perl -C -Mutf8 -ne 'print "MATCH\n" if /pattern/' <file>` 快速驗證 pattern 本身在正確解碼下是否吻合，分離「pattern 寫錯」與「encoding pragma 漏加」兩種可能。
