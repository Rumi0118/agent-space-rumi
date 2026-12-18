# O1 (7) 範圍外發現（disposition 一律 defer，不進 O2）

## OOS-1：分工表引用的 SKILL 現況
$ ls skills | grep -c game-sikulix-skl-deploy
0
$ ls skills | grep -x game-scheduler ; ls skills/_inbox | grep -x game-scheduler
game-scheduler
→ `game-sikulix-skl-deploy` 在 skills/ 與 skills/_inbox/ 皆不存在（下一行確認）；`game-scheduler` 只在 _inbox。SKILL.md:248、:250 的 `[[…]]` 引用因此指向不可載入／不存在的 SKILL。disposition＝defer。
$ ls skills/_inbox | grep -c skl-deploy
0

## OOS-2：SKILL per-game bat 表（SKILL.md:56-61）vs 現況 bat（SKL 目錄）
== Nikke.bat
1:cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
2:"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\Nikke.sikuli
3:echo [%date% %time%] Done. >> D:\GF2.txt
4:exit /b
== GF2.bat
1:cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
2:"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\GF2.sikuli
3:echo [%date% %time%] Done. >> D:\GF2.txt
4:exit /b
== Bahamut.bat
1:cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
2:"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\Bahamut.sikuli
3:exit /b
== Ankulua.bat
1:cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
2:"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\Ankulua.sikuli
3:exit /b
== PokeCard.bat
1:cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
2:"<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\PokeCard.sikuli
3:exit /b
== RebootV4.bat
1:cd /d <DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\
2:call "<DROPBOX-ROOT>\Game\Sikulix.dota.v1.4\Sikulix-new\SKL\runsikulix.cmd" -r ..\RebootV4.sikuli
3:pause
→ Nikke／GF2 有 Done echo＋exit /b；Bahamut／Ankulua／PokeCard 無 Done echo、exit /b；RebootV4 為 call＋pause。六列全部與 SKILL.md:56-61 一致，且皆含 cd /d 與完整引號路徑（S:48-49 的 Standard pattern）。無不一致，無須處置（本節無 finding）。

## OOS-3：`skills/_inbox/game-automation-ops/SKILL.md` 276 行與計畫 55 行之外的內容
SKILL.md 另含計畫未列的章節（SikuliX Screenshot Naming、Post-Run Notification Check），KNOWLEDGE.md 含 openbox-behavior 等；屬後續擴充，非計畫落地缺口。不處置。
