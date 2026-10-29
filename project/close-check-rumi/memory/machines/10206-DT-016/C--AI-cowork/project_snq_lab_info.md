---
name: project-snq-lab-info
description: SNQ-lab-info programs 專案入口與定位；純環境資訊庫，收錄 SNQ 實驗室測試機器連線資訊
metadata: 
  node_type: memory
  type: project
  originSessionId: 6923dd44-fa0b-44e6-89eb-76d0576da639
  modified: 2026-08-28T04:13:02.349Z
---

新建於 2026-08-28，屬於長期 programs（`02-project/programs/SNQ-lab-info/`）。

## 定位

**純環境資訊庫**——只記機器本身的連線資訊（host、SSH port/user、金鑰狀態、已知用途），不含任何任務/修復邏輯。跟 [[reference-synocam-test-env]] / [[reference-srm-vpn-plus-test-env]] 這類單一測試環境 reference 不同，這裡是給多個 program 共用引用的機器清單，避免各專案各自重複記錄同一份機器資訊。

**Why**：建立時機是使用者發現 `jenkins-maintain` program 的 `runtime/ENV.md` 裡已經記了 SNQSynoCamCI.synology.me / SNQ-Auto-1515p.synology.me 兩台機器的 SSH key-based 存取資訊（2026-08-28 當天才設定完成），與其未來每個碰到這兩台機器的 program 都各自重複記一份，不如獨立出一個共用資訊庫。

## 檔案結構

- `INDEX.md` — 專案目的與收錄機器清單
- `ENV.md` — 各台機器詳細連線資訊 + 「新電腦接手加 public key」SOP

## 目前收錄機器

- SNQSynoCamCI.synology.me（hostname 容器內部 `2a20da59cdfc`）
- SNQ-Auto-1515p.synology.me（hostname 容器內部 `60aec21c25c2`）

**How to apply**：之後任何 program 要用到這兩台機器的連線資訊，直接引用這裡的 ENV.md，不要重複複製一份到自己的 runtime/ENV.md。若機器狀態變化（重灌/換 key/換用途），只改這裡。

## 待辦（使用者尚未決定）

`jenkins-maintain/runtime/ENV.md` 目前仍保留這兩台機器的完整重複內容——尚未詢問使用者是否要精簡成指向 [[project-snq-lab-info]] 的連結。下次碰到 jenkins-maintain 時可以問。
