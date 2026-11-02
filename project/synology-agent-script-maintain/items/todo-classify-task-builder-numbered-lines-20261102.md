---
source: close-check-rumi 收尾 Intent 2（token-saving /auto-project-run review，2026-11-02）
original_date: 2026-11-02
status: todo
---

## 從 item 產生「附行號輸入、輸出只填行號」的本地分類 task，目前靠一次性暫存腳本

**現象**：token-saving review 為本地佇列重切分類 task（例如 `ts-cls-trailing-cr-1031`）時，每次都用暫存腳本 `C:\tmp\mk_cls_task.py` 做同一組固定動作：以 `delegate/ts-cls-uprof-1030b` 為範本複製 `check.sh` 與 `task.md`、把 item 內容去掉 `Session Log`／`本地佇列`／`simply-check` 段與空行後寫成 `input/lines.tsv`（`行號<TAB>原文`）、替換 task id、去掉範本的 `## Failure reason` 再接上新的失敗原因。腳本只在本機暫存目錄，沒有進任何資產；下一輪會再從頭寫一次。改用行號格式的原因：逐字抄原文的格式在 9b 本地模型上連續兩輪卡在 [C4]（見 token-saving `todo-local-classify-precision-9b`、`classify-verbatim-non-ascii-c4`），附行號的 `ts-cls-*-1030b` 系列則全部 PASS。

**為什麼 agent 不能直接處理**：收尾流程只負責記錄固定動作；要決定它放進哪個資產（`local-queue` 的 `/local-item` 切 task 步驟，或本專案的 `synology-agent-script` action）並補測試，屬於後續 `/project-run` 的範圍。

**建議下一步**：依 token-saving SPEC 與 `local-queue` SKILL 判斷歸屬（較可能是 `/local-item` 切分類 task 的腳本化步驟），把下列行為做成有測試的腳本：輸入 `<project-root> <item 相對路徑> <新 task id> [失敗原因檔]`，輸出 `delegate/<id>/{task.md,check.sh,input/lines.tsv}`；行尾一律 LF。原暫存腳本內容（24 行 Python）已隨本 item 附在下方，供實作參考。

```python
import sys, os, shutil
proj, item, tid = sys.argv[1:4]
note = open(sys.argv[4], encoding="utf-8").read() if len(sys.argv) > 4 else ""
tpl = os.path.join(proj, "delegate", "ts-cls-uprof-1030b")
dst = os.path.join(proj, "delegate", tid)
os.makedirs(os.path.join(dst, "input"))
shutil.copyfile(os.path.join(tpl, "check.sh"), os.path.join(dst, "check.sh"))
SKIP = ("Session Log", "本地佇列", "simply-check")
out, skip = [], False
for n, l in enumerate(open(os.path.join(proj, item), encoding="utf-8").read().replace("\r", "").split("\n"), 1):
    if l.startswith("## "):
        skip = any(s in l for s in SKIP)
    if skip or not l.strip():
        continue
    out.append("%d\t%s" % (n, l))
open(os.path.join(dst, "input", "lines.tsv"), "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
t = open(os.path.join(tpl, "task.md"), encoding="utf-8").read().replace("\r", "")
t = t.replace("ts-cls-uprof-1030b", tid)
t = t.split("\n## Failure reason")[0].rstrip("\n") + "\n"
if note:
    t += "\n" + note.rstrip("\n") + "\n"
open(os.path.join(dst, "task.md"), "w", encoding="utf-8", newline="\n").write(t)
```
