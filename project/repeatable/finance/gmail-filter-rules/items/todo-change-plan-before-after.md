# 變更清單「改前→改後」（待使用者點頭，U9）

**狀態**：已套用（2026-12-03），例外：A1 未放 service@eltaott.tv（混合寄件者）、B12 的 #23 使用者裁示不加；詳見 runtime/RESUME.md「進度（2026-12-03）」｜2026-12-02 建立｜來源：XML 備份 `runtime/backups/mailFilters_20261201_2343_before-any-change.xml`（編號＝XML 條目順序）＋ items/todo-f1-f12-dispositions.md ＋ items/todo-collect-ad-sender-addresses.md
**執行方式**：U10 在 Gmail 介面逐條改；U1 動手前先匯出 XML；U5 新規則勾「也套用到符合的對話」。

## 先釐清的事實（原因已查明）
- 收件匣殘留廣告的原因＝XML 裡根本沒有這些實際寄件地址（ELTA.TV、萬家福 EDM、CGTrader、Claude 電子報、哈佛商業評論 podcast 都不在任何篩選器）；Instagram 實際地址 `notification@priority.instagram.com` 不符 #29 的 `*mail.instagram.com`；Feedly 實際 `email.feedly.com` 不符 #35 的 `*@em.feedly.com`。
- photobucket（#17 #35 #52）與 flickr（#38 `flickrteam@arrow.flickr.com`）本來就已歸 11.新聞＋略過收件匣，不在收件匣；但已讀只有 #17、#52 有，#35、#38 沒有，所以 flickr 行銷信目前未標已讀；flickrteam 同一地址混有行銷與動態、資安通知；使用者裁示「其他的先維持」、U4 混合寄件者先不動，所以 #38 不動，整個地址不標已讀。

## A. 新增篩選器
| 編號 | 條件（from） | 動作 | 內容判讀依據 |
|---|---|---|---|
| A1 | EDM@mkt.uni-prosperity.com.tw、service@eltaott.tv、digest@mailing.cgtrader.com、team@email.feedly.com、podcast@mail.hbrtaiwan.com、no-reply@email.claude.com、no-reply@mail.gryphline.net（明日方舟，使用者：「算推銷」） | 標籤 11.新聞＋略過收件匣＋標已讀（U2），並套用到舊信（U5） | 內容皆為推銷／行銷電子報（collect 項判讀表，D2a）；標籤依使用者原話「行銷也是全部歸新聞」（F2） |
| A2 | 在 #29（12.社群）的 from 加 `notification@priority.instagram.com` | 沿用 #29 既有動作（已讀、略過收件匣），套用舊信 | U3（內容為 Instagram 社群通知） |
| A3 | 在 #44（02.銀行/支付）的 from 加 `no.reply@jkopay.com` | 沿用 #44 動作，套用舊信 | F2 街口帳號通知歸 02.銀行 |

## B. 既有篩選器修改
| 編號 | 改前 | 改後 | 依據 |
|---|---|---|---|
| B1 #17 | 含 `*apple.com`、`*itunes.com`（11.新聞，已讀） | 移除這兩項；`*apple.com`、`*itunes.com` 加進 #28（03.帳號通知） | F1 |
| B2 #13 | #28 含 `*paypal.com` | `*paypal.com` 從 #28 移到 #13（02.銀行）；`paypal@e.paypal.com` 使用者裁示「維持原樣」，不動 | F2 |
| B3 #24 | 04.工作含 `noreply@synologynotification.com`（同時 #28 也有） | 從 #24 移除，只留 #28（03.帳號通知）；`*@synology.com` 仍留 04.工作 | F3 |
| B4 #4（Asana） | 轉寄 rumilu@synology.com | 移除轉寄（標籤與已讀不動） | F3/F10「轉寄不需要了」 |
| B5 #41（fugle） | 轉寄 rocksteadyc@gmail.com | 移除轉寄 | F10「轉寄不需要了」 |
| B6 Pinkoi | #17 service@、#31 update@／pinkoimail、#35 noreply-account@、#38 noreply-promo@ 分散在 11.新聞 與 03.網路購物 | 全部歸 03.帳號通知/網路購物（移除 #17 #35 #38 內的 pinkoi 地址，加入 #31） | F4「整理成一個標籤」（使用者「照建議 (Recommended)」） |
| B7 Google | #40 `*google.com`（03.帳號通知/Google）；另 #6 calendar-notification／noreply-maps-timeline、#27 payments-noreply、#31 googleplay-noreply、#35 news-googleplay | 各條移除這些 google 地址，統一由 #40 一個標籤處理 | F5「整理成一個標籤」（使用者「照建議 (Recommended)」） |
| B8 #25 | 台新特定地址＋`*taishinbank.com.tw` | 移除被 `*taishinbank.com.tw` 涵蓋的具體地址 | F6 |
| B9 #11 | `mma@sinopac.com` ＋ `*@sinopac.com` | 移除 `mma@sinopac.com` | F6 |
| B10 #17 | `hbrtaiwan@cwgv.com.tw` 出現兩次 | 刪一個 | F7 |
| B11 #3 | `subject:(生日)`→11.新聞/生日 | 刪除整條 | F9 使用者原話「拿掉這條」 |
| B12 F8 | 缺「永不移至垃圾郵件」：#4、#23、#27、#40、#41、#42、#48、#49、#50、#51、#52、#53、#54、#55、#56–#62（已用 XML 核對） | 全部補上 | F8「全部補上」（含 #23；#23 補上後的實際效果未檢查） |

## C. 暫不動（理由）
- Patreon、OneDrive 回憶、Meta 公告、Notifications2、萬家福資安通知（非推銷）。
- Microsoft 與 Anthropic 其他地址（混合寄件者，U4）。
- #6/#7 重疊細修、F6 的 #36 #39 #30 等其餘冗餘地址：改該條時再逐條列差異。
- F12 拆條、U6 11.新聞統一已讀、#23 與已讀的關係：另見 todo-restructure-split-and-unify、todo-verify-markread-vs-00unread。

## 完成條件
使用者回「照這份做」（或指出要改的條）→ 才匯出 XML 並開始逐條改。

## 執行前對照（2026-12-02 23:43，只讀 XML 備份，未動 Gmail）
- A1–A3 的新地址目前不在任何篩選器（#55 只有 `event-news@mail.hbrtaiwan.com`，與 A1 的 podcast 地址不同）。
- B1–B6、B8–B11 的「改前」內容與 XML 相符；B12 缺「永不移至垃圾郵件」的清單與 XML 完全一致。
- 清單沒寫到的兩處：#38 `paypal@mail.paypal.com`（B2 後同時符合 #13 的 `*paypal.com`，現在也同樣和 #28 重疊）；#29 `*@plus.google.com`（B7 未列，仍會和 #40 `*google.com` 重疊）。照原清單不改，執行到時列給使用者看。
- B6 提醒：#17 有標已讀、#31 沒有，所以 `service@pinkoi.com` 移過去後不再自動標已讀。
- #28 from 現為 1081 字，B1/B2 後略增；單條上限值未檢查。

## 2026-12-08 第二批（使用者裁示「整批改」；22:12 套用完成並比對）

結果：64 條；改後備份 runtime/backups/mailFilters_20261208_2212_after-batch2.xml；寄件地址前後 530 個無增減，C4 與核准字串逐字相同。剩新來信驗證。以下為套用前的清單與查證紀錄。
- C1 #55（5 個寄件者）：整條加「標示為已讀」。
- C2 #38（41）拆成兩條；移到「標已讀」的 24 個：ntd-service@ap.ntdtv.com、marketing-tw@mail.sony.tw、chanchao_edm@e-mail.chanchao.com.tw、*greenpeace.org、no_reply@email.mindmanager.com、no-reply@mail.ncku.edu.tw、news@updates.ubisoft.com、*@asuswebstorage.com、MKT@asuswebstorage.com、service@asuswebstorage.com、*info.hbrtaiwan.com、email@edm.uniqlo.tw、donotreply@zeczec.com、taiwan@tw.mkt.samsung.com、*@edm.sony.com.tw、crm_asia@samsung.com、no-reply@daily.techbang.com、*@edm.techbang.com、service@regentint.com.tw、jkosapp@jkos.com、hiyesmarketing@gmail.com、hbrtaiwan@epaper.cwgv.com.tw、edm.user@u-shopping.com.tw、*@news.nianticlabs.com。其餘 17 個維持原樣。
- C3 #35（36）拆成兩條；移到「標已讀」的 11 個：*sogo.com.tw、*@greentw.greenpeace.org、*mgplay.com.tw、*@cmoney.*tw、ec-system@mm.gu-global.com、visa@mailmall.post.gov.tw、*@gvm.tw、contact@info.foodpanda.hk、new@applemusic.com、gvm@epaper.cwgv.com.tw、epaper@rutenedm.com.tw。其餘 25 個維持原樣。
- C4 #23：條件改為 is:unread 並排除廣告寄件者。排除名單＝C1~C3 的 40 個，加上既有已讀新聞篩選器（XML entry 16、51、62，共 58 個，含 momo、Photobucket）中讀過主旨確認為廣告者（確認中）。

### 2026-12-08 C4 名單確認（只看每個寄件者最多 8 封主旨，未開信）
- 既有已讀新聞寄件者 58 個：18 個有來信、40 個查無（垃圾郵件／垃圾桶未搜），查無者不列入排除。
- 納入排除 14 個：edm@momo.com.tw、community@photobucket.com、member@edm.happygocard.com.tw、news.mybank.com.tw、EDM@mkt.uni-prosperity.com.tw、bank.csc@inedm.ctbcbank.com、digest@mailing.cgtrader.com、team@email.feedly.com、podcast@mail.hbrtaiwan.com、no-reply@mail.gryphline.net、enews@rutenedm.com.tw、noreply@goyourlife.com、Return@news.cph.com.tw、no-reply@email.claude.com。
- 不排除 4 個（含通知）：*@informationservices.hsbc.com.tw（帳戶安全提醒）、do-not-reply-support@lastpass.com（安全通知）、*email.decathlon.tw（帳號即將刪除通知）、*@blood.org.tw（檢驗報告）。這 4 個目前仍是自動已讀＋略過收件匣。
- C4 條件（51 項）：`is:unread -from:{...}` 約 1187 字元（OR 寫法 1337）。Gmail 實際字數上限未驗證，套用時驗。
- C3 的 *@cmoney.*tw 中段萬用字元在排除條件以 @cmoney.com.tw 代替，實際寄件地址套用前核對。

### 2026-12-08 維持原樣的名單與套用注意
- C2 維持原樣 17：no-reply@sonymobile-promotion.com、sub1@cw.com.tw、*@mail.benesse.com.tw、help@eobot.com、*canalplus-maurice.com、paypal@mail.paypal.com、no-reply-contacts@flickr.com、service@mail01u.yuantabank.com.tw、CTI_Service@yuanta.com、flickrteam@arrow.flickr.com、crm.marketing@samsung.com、hello@email.shopback.com.tw、deals@email.shopback.com.tw、onlineservice@cht.com.tw、ec_events@transglobe.com.tw、servicepromotion@transglobe.com.tw、*@mc-vision.net。
- C3 維持原樣 25：epaer@mail.yuantabank.com.tw、*@news.spotifymail.com、FCB@news.firstbank.tw、hello@spotify.com、angel008300@crm945.com、gpea.hk@act.greenpeace.org、epaper@mail01u.yuantabank.com.tw、Service@mhu.taipeifubon.com.tw、support@photobucket.com、edm@rutenedm.com.tw、mailerd@books.com.tw、citibank@emailapps.globalcommon.citi.com、market@asuswebstorage.com、replies@t.logmein.com、info@gomaji.com、*asus.com、no_reply@mindjet.com、hello@e.happycashcard.com.tw、mailperformance@aasi.espmp-agfr.net、services@org1-mailhunter.standardchartered.com.tw、*@em.feedly.com、reply@pub.zinio.com、no-reply@yahoo.com.tw、info@mkt.samsung.com、noreply@mi.com。
- C1～C3 依 U5「也套用到舊信」套用舊信；勾選時整條動作套到該條所有符合的舊信。C4 只影響之後的新信是否被貼標籤，舊信已貼的 00.unread 由使用者手動移除（U7）。
- C4 排除條件中的網域寫法會一併涵蓋同網域的查無地址（例：market@asuswebstorage.com、gpea.hk@act.greenpeace.org）。

### 2026-12-08 審查與查證（/initiative、/simply-check）
- `simply-1 | yes | evidence: items/todo-change-plan-before-after.md:49-66 與 runtime/RESUME.md:79-86 的限制與機制都有出處：C1～C4 的範圍與「只排除確定是廣告」見 requirements-raw.md:129-130；先匯出 XML、點頭才改、套用舊信、00.unread 手動移除見 agent/PROJECT.md §2 U1/U9/U5/U7；混合寄件者不排除見 U4；新來信驗證見 §1 G2 與 §5；RESUME.md:86 的 /initiative 讀檔提案（尚待點頭）可對到 requirements-raw.md:119 的使用者原話；「最多 8 封主旨、未開信」與字數上限未驗證屬未查事實註記。 | deviation: `
- 使用者貼的 momo 信（主旨「剛剛系統跳出全新折價券通知」）12:03 開信確認寄件者＝edm@momo.com.tw，在 C4 排除名單內。
- 12-08 使用者裁示「整批改」（見 requirements-raw）。可直接貼的字串在 runtime/apply-batch2-strings.md；C2 41＝17＋24、C3 36＝25＋11，與 12-03 匯出 XML 一致；C4 實為 50 項、1151 字元（*@gu-global.com 改網域寫法後併掉 ec-system@mm.gu-global.com）。
- 網域寫法會涵蓋兩個原訂維持原樣、目前查無來信的地址：gpea.hk@act.greenpeace.org（C2 的 *greenpeace.org 標已讀條與 C4 排除）、market@asuswebstorage.com（C2 的 *@asuswebstorage.com 與 C4 排除）。
- C4 存檔前驗：Gmail 接受字數；排除清單去掉了 * 號，用 from:{...} 搜尋確認 sogo.com.tw、mgplay.com.tw、cmoney.com.tw 等網域項目搜得到原本的信。

## 2026-12-09 第三批：收件匣舊信（61 封，寄件者皆無篩選器；使用者 ASK 裁示 16:5x 全選「Recommended」）
收件匣 2026-12-09 16:51 讀取：61 封全為已讀舊信（3/29～12/4）。裁示與待建篩選器（皆「也套用到舊信」U5）：
1. 愛爾達 service@eltaott.tv：標題含「系統信件」或「停止自動續約」→ 03.帳號通知＋封存（4 封）；其餘促銷（14 封）→ 11.新聞＋標已讀＋封存。
2. Anthropic 網域 mail.anthropic.com／email.anthropic.com（11 封）→ 03.帳號通知/數位生活＋封存（不標已讀）。
3. OneDrive photos@onedrive.com「這一天的回憶」（7 封）→ 11.新聞＋標已讀＋封存。
4. 其餘單封寄件者（帳號／條款通知、發票、收據；先逐封看內容再套用）→ 03.帳號通知＋封存：no-reply@news.uni-prosperity.com.tw、noreply@email.meta.com、support@wechat.com、Safe@cht.com.tw、msa@communication.microsoft.com、no-reply@info.patreon.com、beanfun@tw.service.beanfun.com、noreply@tm.openai.com、eservice@cwa.gov.tw、noreply-tw@services.decathlon.com、sys@ns1.ecpay.com.tw、do_not_reply@line.me、invoice_services03@uxb2b.com、mailer@xsolla.com、notifications2@crahealth.com、no-reply@cc.yahoo.com、noreply@mail.app.supabase.io。
5. 連動：愛爾達促銷與 OneDrive 回憶是標已讀的廣告，需加進 C4（00.unread）排除名單，否則新信仍會被貼 00.unread。
狀態：尚未動篩選器；動手前依 U1 先匯出 XML。
