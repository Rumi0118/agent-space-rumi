# 舊 TODO.md 第 27 行（待辦）

- 來源：舊備份 repo 的 `TODO.md` 第 27–39 行，2026-12-19 依性質分到本專案；原文如下，個資已換成佔位符。

---

- [ ] **[遊戲點擊][Claude] SikuliX 啟動 BAT 的 Done echo 作用不如預期且 LOG 位置需調整**（sonnet）
  原文：
  遊戲點擊 sikulix 要啟用的 BAT 有一行 echo [%date% %time%] Done. >> D:\GF2.txt
  作用不如預期，存 LOG 位置也要調整
  ```
  cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
  "<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\GF2.sikuli
  echo [%date% %time%] Done. >> D:\GF2.txt
  exit /b
  ```
