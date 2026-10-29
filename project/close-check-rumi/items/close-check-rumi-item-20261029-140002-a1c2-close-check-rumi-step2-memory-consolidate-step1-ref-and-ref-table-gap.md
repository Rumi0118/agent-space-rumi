# close-check-rumi.md 步驟 2 引用 /memory-consolidate 步驟 1 但 _pending-removal.txt 不在該步驟，核對表漏列此跨檔引用

## 現象

`commands/close-check-rumi.md` 步驟 2（約第 28 行）指向 `/memory-consolidate` 步驟 1，但 `_pending-removal.txt` 實際出現在 memory-consolidate 的步驟 6.3 與 7；`## 步驟引用核對` 表也沒有列這條跨檔引用。

來源：2026-10-29 run memory-consolidate-and-merge-project（7c3e）gate-qa 第 5 輪 note。

```reverify
manual: needs human judgment
```

## 建議下一步

對照兩檔，修正引用步驟編號並把此跨檔引用補進核對表。
