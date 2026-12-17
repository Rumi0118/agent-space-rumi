# 篩選器盤點 F1–F12：請使用者裁決

**狀態**：裁決已齊（2026-12-02）；落實見 todo-change-plan-before-after｜2026-12-01 建立

## 依據
`runtime/AUDIT_20261201.md` F1–F12；使用者要求分組口語問（U12）。回答逐字在 requirements-raw.md「F1–F5 第一組 ASK 回答」。

## 已裁決（第一組）
- F1：Apple 帳號信只留 03.帳號通知。
- F2：線上支付（PayPal、LINE Pay、全支付、街口支付等）的帳務/帳號通知歸 02.銀行（支付）；行銷全歸 11.新聞。
- F3：Synology 工作信歸 04.工作；家裡 NAS 通知歸 03.帳號通知。
- F3/F10：使用者原話「轉寄不需要了／Asana 以後用不到了」；範圍（Asana、Fugle、Synology 相關轉寄）以原話為準，列變更清單時逐條確認。
- F4、F5：Pinkoi、Google「整理成一個標籤 (Recommended)」（使用者原話）。

## 已裁決（第二組，逐字在 requirements-raw.md）
- F6、F7：簡化網域已涵蓋的重複地址、刪 11.新聞 內重複的 hbrtaiwan@cwgv.com.tw（先匯出 XML，依 U9 列清單）。
- F8：沒有「永不移至垃圾郵件」的篩選器全部補上。
- F9：拿掉 `subject:(生日)` 那條（使用者原話：「拿掉這條」）。
- F11：先用 Gmail 搜尋近年來信，結果列給使用者決定刪不刪（唯讀，進行中）。

## 待做
- F12 單條過大：屬拆條整理，併入 todo-restructure-split-and-unify，列變更清單時一併給使用者確認。

## 完成條件
每條 F 有使用者的決定。

## F11 查證結果（2026-12-02，Gmail 搜尋 in:anywhere，唯讀）
- 仍有來信：community@photobucket.com（約每 4 天一封，最新 11/30）、flickrteam@arrow.flickr.com（最新 3/9）。
- 已無來信：noreply@xmarks.com（唯一一封 2014/5/27）；wunderlist.com、travian.tw、travian.hk、traviangames.com、plus.google.com 搜不到任何信。
- 使用者裁決：四個沒來信的舊服務「都留著」；photobucket、flickr「看一下信件內容是什麼再給一次建議」（讀信件內容中）。
- 對照 XML 備份：wunderlist 在 11.新聞 大條、xmarks 在 03.帳號通知、travian 在 08.GAME、plus.google 在 12.社群（皆為各條篩選器內的其中一個地址）。
- F2 裁示延伸：街口（no.reply@jkopay.com）目前信件在收件匣；LINE Pay、全支付等寄件地址尚未在 XML 查證。
- 信件內容（2026-12-02 讀主旨，唯讀）：photobucket＝全是行銷／召回信（「Your 48 photos. A look back, on us.」「45% off…」「You looked good back then.」「We found you.」）；flickr 5 封＝「[Flickr] Raviede的新項目」(3/9，追蹤對象動態)、「Data Security Incident Notice」(2/6，資安事件通知)、Pro 8 折優惠(2025/12/16)、MyFlickrYear(2025/12/3)、你的最佳射擊2025(2025/12/2)；除資安事件通知與動態通知外為行銷。
- 使用者裁決（原話「確認是行銷的部分都改成廣告處理／其他的先維持」，見 requirements-raw.md）：photobucket 行銷信與 flickr 行銷信（Pro 折扣、MyFlickrYear、最佳射擊）→ 廣告處理（U2）；flickr 動態通知與資安事件通知先維持現狀。flickrteam@arrow.flickr.com 同時寄行銷與其他，依 U4 須先確認如何區分才能建規則。
- 收件匣最後 8 列已讀（見 collect 項）；LINE Pay／全支付 Gmail 搜尋無任何來信。
