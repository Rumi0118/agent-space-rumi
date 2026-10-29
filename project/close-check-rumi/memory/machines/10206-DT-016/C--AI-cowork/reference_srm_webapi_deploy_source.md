---
name: reference-srm-webapi-deploy-source
description: SRM webapi/deploy 兩個 skill（srm-webapi/srm-deploy）背後真實 source repo 位置、存取方式、正確 branch
metadata: 
  node_type: memory
  type: reference
  originSessionId: 3613ccdb-b974-4961-94f5-4306429d27fc
  modified: 2026-08-27T03:38:29.760Z
---

`03-skills/automation/srm-webapi/` 與 `03-skills/automation/srm-deploy/` 兩個 skill 的內容依據以下真實 source（SKILL.md 依規格未寫死路徑，只引用本筆記）：

- SSH 存取：`ssh -p 23231 -i ~/.ssh/id_ed25519 root@rumi725p.synology.me`（同 [[reference-synocam-test-env]] 的 Jenkins CI master，已在 settings.json allow-list）
- webapi source：`/home/jenkins/SRM/source/python-synosrmwebapi`
- deploy source：`/home/jenkins/SRM/source/python-synosrmdeploy`
- **正確 branch 是 `build_test_network`，不是 `master`**——兩者差異很大（webapi repo 上 `build_test_network` 比 `master` 多 1524 行/少 92 行，跨 mesh.py/network.py/security.py/system_control.py/traffic_control.py(新檔)/wifi.py 等檔案）。讀取一律用 `git show origin/build_test_network:<path>`，不要 `git checkout`（這是共用 Jenkins checkout，切 branch 會弄髒其他人的工作目錄）。

Why: SRM 自動化測試實際運作以這條 branch 為主，master 已過時/不同步。這是使用者在 2026-08-27 明確糾正的一點。
How to apply: 未來要更新這兩個 skill 的內容、或有其他 SRM 相關任務需要讀 webapi/deploy 原始碼時，用這筆記的路徑與 branch，不要憑記憶假設 master 可用。
