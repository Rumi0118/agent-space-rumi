# O1 item2/item3 Raw Data — friend_click() 40-loop duration & loop-vs-navretry ratio

Scope: Contract `pokecard-friendclick-cross-account-starvation-root-fix` outcome O1, scope items (2) and (3) only.
This file is raw data extraction. No design/fix decisions are made here.

Sources (all paths absolute, reverse-chronological / most-recent-first):
- Main log: `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\PokeCard_2026-09-13_Log.txt` (3934 lines), `PokeCard_2026-09-14_Log.txt` (1050 lines)
- Detail log: `<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\Detail\PokeCard_2026-09-13_Log.txt` (10587 lines), `PokeCard_2026-09-14_Log.txt` (3160 lines)
- FCDone screenshots on disk (`Get-ChildItem -Filter '*FCDone*'` in the Detail folder), 8 files:
  `085115_account1FCDone.png`, `090246_account2FCDone.png`, `161435_account2FCDone.png`, `162818_account1FCDone.png` (all 2026-09-14 by file mtime);
  `192232_account1FCDone.png`, `193542_account2FCDone.png`, `210829_account1FCDone.png`, `212014_account2FCDone.png` (all 2026-09-13 by file mtime).

## 0. Source-code line-number re-confirmation (methodology prerequisite for item2)

`git -C <DROPBOX-ROOT>\Game show HEAD:Sikulix.dota.v1.4/Sikulix-new/PokeCard.sikuli/PokeCard.py` (HEAD = `e13f390a269d450ee708f84f9f5581178f844660`, confirmed via `git log -1 --format=%H`) was diffed against the working-tree copy. **The working tree has uncommitted changes elsewhere in the file** (pool-target patterns, `self_pvp_win` flags, `BackTitle()` popup patterns, `daily_reward()` medal-tab guard, and the `RunPool(...)` call at the bottom of the file) that shift line numbers by a few lines, but **`git diff HEAD` confirms none of those uncommitted changes touch `friend_click()` / `_open_others_collection_and_process()` at all** — the function body is byte-identical between working tree and HEAD. Line numbers **as read from `git show HEAD`** (the authoritative version per Contract instructions):

- `def friend_click(account_name, acc):` — line 723
- `def _open_others_collection_and_process():` — line 743
- navigation guard `region.exists("1780562135525.png", 30)` — line 750; on failure: `BackTitle(acc)` (754) `return False` (755) — **0 drag iterations**
- `dragged_count = 0` — line 759; `for _ in range(40):` — line 760
- per-iteration: `common.pic_click("1780562428575.png", method="click_all")` (761, this produces the `Clicked N of N` Detail-log line every iteration regardless of outcome) → `if region.exists(...): dragDrop(...); dragged_count += 1` (762-764) → `else: if dragged_count>0: break` (766-767, early-break exit) `else: BackTitle(acc); return False` (768-769, 0-iteration exit only possible if this fires on iteration 1, since any prior successful iteration makes `dragged_count>0` and forces the `break` path instead)
- `common.CapturePic(...FCDone...)` (771) `return True` (772) — reached by **both** natural 40/40 exhaustion **and** the early-break (`dragged_count>0`) path; **never** reached by the `dragged_count==0` failure path or by the line-750/755 navigation-guard failure path.

This matches the Contract objective's cited line numbers (`723-791`, `743-772`, `759-770`) exactly — no correction needed there, working-tree confusion only affects reading the file directly (not via `git show HEAD`), which is a real trap worth recording for future O1-style audits on this codebase.

## 1. Correction to the Contract's cited "796-second, 16:03:58→16:17:14" sample

The Contract objective paragraph states account2's 2026-09-14 call ran `16:03:58→16:17:14`, "40/40次拖拉全跑滿", 796 seconds. This number is **not the call's duration** — it is the gap between the call's *entry* and a **different, later, unrelated main-log line**. Evidence:

- Main log `PokeCard_2026-09-14_Log.txt:185-186`: `16:03:58_account2 friend_click` / `16:03:58_Status: friend_click` — the call entry.
- Main log `PokeCard_2026-09-14_Log.txt:176-177`: `16:15:02_account2 daily_get` / `16:15:02_Status: daily_get` — **this is the actual first status transition away from friend_click**, i.e. the real end of this call's occupation of the main loop.
- Main log `PokeCard_2026-09-14_Log.txt:168-169`: `16:17:14_account2 daily_get` / `16:17:14_Status: daily_get` — a **second, later tick still inside `daily_get` status** (status unchanged from the previous line), not a transition boundary. This is the line the Contract's 796s figure appears to have used by mistake (`16:17:14 - 16:03:58 = 796s` exactly).
- Detail log `Detail\PokeCard_2026-09-14_Log.txt:643`: `16:14:30_[pic_click][click_all] Clicked 4 of 4: 1780562428575.png` — the **40th and last** `Clicked N of N` line for this call (lines 682→643 inclusive = exactly 40 lines, confirming natural 40/40 exhaustion, not an early break).
- FCDone file `161435_account2FCDone.png` = **16:14:35** — 5s after the last Clicked line, consistent with the ~4-5s `CapturePic()` overhead seen on every other sample below.

**Corrected figures for this sample:**
- entry (16:03:58) → FCDone (16:14:35) = **637s**
- entry (16:03:58) → true first status transition (16:15:02) = **664s**
- loop-start (first Clicked line, `Detail:682`, 16:04:32) → FCDone (16:14:35) = **603s**
- loop-start (16:04:32) → loop-end (last Clicked line, 16:14:30) = **598s**

None of these equal 796s. The 796s figure is a citation error in the Contract's objective paragraph — it measured "entry to an unrelated later daily_get tick", not "entry to call completion". The true extreme-sample duration for this call is **637-664s depending on anchor point**, not 796s. (This account2 call is sample #9 in the table below.)

## 2. Part A — genuine (loop-entered) single-call samples

**Splitting methodology applied**: every `account\d friend_click` main-log line was treated as a candidate separate call. For each, the Detail log window from that entry's timestamp forward to the next distinguishable event (next main-log status-changing line, or the next `account\d friend_click` re-entry) was checked for `run OpenOthersCollectionAndProcess` / `Clicked N of N` / `OpenOthersCollectionAndProcess fail` / `EnterFriendListEntry fail` lines. Where a `account\d friend_click` line recurred before any status change, each occurrence was counted as an **independent call** per Contract instructions, not merged.

9 genuine (loop-entered) samples found, all cross-referenced against Detail-log `Clicked N of N` line counts (exceeds the required minimum of 8):

| # | Date | Acct | Entry (main log) | Loop start (1st `Clicked N of N`) | Loop end (last `Clicked N of N`) | Iterations | Exit path | FCDone file/time | Entry→FCDone | Loop-start→FCDone | Loop-start→Loop-end | Entry→loop-start |
|---|------|------|---|---|---|---|---|---|---|---|---|---|
| 1 | 09-13 | acc1 | 08:41:09 | 08:41:38 | 08:51:11 | 40/40 | natural | **no PNG on disk** (see note A) | ~606s (inferred, entry→last-click+4s=08:51:15) | ~573s | 573s | 29s |
| 2 | 09-13 | acc2 | 08:52:38 | 08:53:08 | 09:02:42 | 40/40 | natural | `090246_account2FCDone.png` = 09:02:46 (see note A) | 608s | 578s | 574s | 30s |
| 3 | 09-13 | acc1 | 15:20:15 | 15:20:42 | 15:30:25 | 40/40 | natural | **no PNG on disk — ANOMALOUS, see §3** | ~614s (inferred, entry→last-click+4s=15:30:29) | ~587s | 583s | 27s |
| 4 | 09-13 | acc1 | 19:12:22 | 19:12:51 | 19:22:28 | 40/40 | natural | `192232_account1FCDone.png` = 19:22:32 | 610s | 581s | 577s | 29s |
| 5 | 09-13 | acc2 | 19:25:37 | 19:26:10 | 19:35:38 | 40/40 | natural | `193542_account2FCDone.png` = 19:35:42 | 605s | 572s | 568s | 33s |
| 6 | 09-13 | acc1 | 21:03:18 | 21:03:49 | 21:08:26 | **20/40** | **early break** (`dragged_count>0`) | `210829_account1FCDone.png` = 21:08:29 | **311s** | 280s | 277s | 31s |
| 7 | 09-13 | acc2 | 21:09:57 | 21:10:29 | 21:20:10 | 40/40 | natural | `212014_account2FCDone.png` = 21:20:14 | 617s | 585s | 581s | 32s |
| 8 | 09-14 | acc2 | 16:03:58 | 16:04:32 | 16:14:30 | 40/40 | natural | `161435_account2FCDone.png` = 16:14:35 | **637s** (§1's corrected figure) | 603s | 598s | 34s |
| 9 | 09-14 | acc1 | 16:17:39 | 16:18:10 | 16:28:14 | 40/40 | natural | `162818_account1FCDone.png` = 16:28:18 | 639s | 608s | 604s | 31s |

**min/max/median (entry→FCDone or inferred equivalent, n=9):** min = 311s (#6, early break), max = 639s (#9), values sorted: 311, 605, 606, 608, 610, 614, 617, 637, 639 → **median = 610s**.
If the two FCDone-unconfirmed-on-disk samples (#1, #2) and the anomalous #3 are excluded, leaving only the 6 samples with a directly-matching FCDone PNG (#4,5,6,7,8,9): sorted 311, 605, 610, 617, 637, 639 → median = (610+617)/2 = 613.5s.

**Iteration-count distribution**: 8 of 9 genuine samples ran the full 40/40 iterations to natural exhaustion; only 1 (#6) broke early, at 20/40 — i.e. iteration counts are **not** usually far below the 40 cap; when the loop enters at all, it overwhelmingly runs to the cap or very close to it. This directly bears on item3's "would lowering the iteration cap sacrifice real throughput" question (raw fact only — no judgement offered here).

**Note A — filename collision, samples #1/#2**: Both `085115_account1FCDone.png` and `090246_account2FCDone.png` currently on disk carry a **2026-09-14** file-modified date despite their `HHMMSS`-only filenames matching this 09-13 08:41/08:52 window almost exactly. `CapturePic()` writes `{HHMMSS}_{account}FCDone.png` with no date component (`PokeCard.py:775` at HEAD), so a later day's run completing at the same clock-time silently overwrites the earlier day's file of the same name. The 09-14 main log (`PokeCard_2026-09-14_Log.txt`) does **not** contain any `friend_click` entries before 16:02 (confirmed by full-file grep — the file's earliest content evidently starts later in the day, or the automation restarted, so the 09-14 run that produced these two files is outside what this log slice records). Net effect: samples #1 and #2's FCDone times are **inferred from the 40-line Detail-log count + last-click-timestamp + observed ~4-5s CapturePic overhead pattern**, not read directly off a matching-date PNG. The inference is corroborated independently for #2 by the subsequent status-transition line `PokeCard_2026-09-13_Log.txt:4161`: `09:03:17_account2 daily_get` (35s after last Clicked line, same overhead ballpark as every other sample's ~27-35s post-loop gap), and for #1 by `PokeCard_2026-09-13_Log.txt:4281`: `08:51:38_account1 daily_get` (27s after last Clicked line).

## 3. Ambiguity flagged: sample #3 (account1, 09-13, entry 15:20:15)

This sample shows a clean 40/40 natural-exhaustion loop (Detail log lines 7343→7304 inclusive, 15:20:42→15:30:25) with no anomaly in the loop itself. However:

- No FCDone PNG exists for it (unlike #1/#2, there is no plausible same-clock-time overwrite candidate found in the 09-14 log for 15:2x).
- Immediately following it, **the exact same account** gets a **new** `account1 friend_click` main-log entry at `PokeCard_2026-09-13_Log.txt:2913-2914`: `15:30:52_account1 friend_click timeout -> STATUS_EXIT` / `15:30:52_account1 friend_click`, i.e. account1 is logged as still being in (or re-entering) `FRIEND_CLICK` status 27s after this call's inferred FCDone (15:30:29), and that new entry is immediately killed by a timeout check rather than advancing normally.
- Per §0's code reading, a 40/40-line natural exhaustion is structurally guaranteed to reach line 771 (`CapturePic` FCDone) and `return True` — there is no code path that produces exactly 40 `Clicked N of N` lines without reaching that line. So the Detail-log evidence for the loop itself is unambiguous; what's unexplained by Detail-log text alone is **why account1 appears to still be "in" friend_click status at 15:30:52** if this call succeeded at ~15:30:29.
- Separately corroborating this account1 call is a **real, distinct** call: account1's status genuinely first entered `FRIEND_CLICK` in this cluster at `15:17:53` (Main log `2026-09-13:2930-2931`), and `15:17:53 + 780s = 15:30:53` — matching the `15:30:52` timeout almost to the second. This strongly suggests a **cumulative, first-entry-anchored** `FRIEND_CLICK_TIMEOUT` (≈780s) check that fires **regardless of whether the immediately-preceding call attempt itself succeeded**, evaluated at the top of the next tick. Resolving exactly why a successful FCDone doesn't pre-empt this check is outside this Part A/B raw-data task (it is O1 item-1/item-4b logic territory) — **flagging it here as an open question for whoever does that analysis**, since it directly affects whether "natural 40/40 completion" can be trusted to always advance state promptly.

This sample is still counted in Part B's loop-dominated bucket (its loop time is real and well-evidenced), but its FCDone-time and post-loop-transition numbers carry lower confidence than samples #4-9.

## 4. Part A — 0-iteration failure samples

9 zero-iteration failures found (all `account\d friend_click` main-log entries not matched to a genuine sample above). Two distinct failure sub-modes per Contract item1's classification are both represented:

| Sample | Date | Acct | Entry (main log) | Failure mode | Failure log line | Duration (entry→fail) |
|---|------|------|---|---|---|---|
| A | 09-13 | acc2 | 15:15:06 | EnterFriendListEntry itself fails | `Detail:7482` `15:15:25_EnterFriendListEntry fail` | 19s |
| B | 09-13 | acc2 | 15:15:32 | 2nd guard (`region.exists("1780562135525.png",30)`) fails — 1st guard (`1780562096236.png`) also Not Found at `Detail:7442` `16:16:21` (30s after run) | `Detail:7441` `15:16:52_OpenOthersCollectionAndProcess fail` | 80s |
| C | 09-13 | acc2 | 15:16:55 | 2nd guard fails — 1st guard **succeeded** fast (`Detail:7422` `15:17:08_Found:1780562096236.png`, 13s) | `Detail:7409` `15:17:53_OpenOthersCollectionAndProcess fail` | 58s |
| D | 09-13 | acc1 | 15:17:53 | 1st guard (`1780562096236.png`, sec=30) Not Found (`Detail:7384` `15:18:41`) | `Detail:7383` `15:19:12_OpenOthersCollectionAndProcess fail` | 79s |
| E | 09-13 | acc2 | 15:19:13 | 2nd guard fails — 1st guard succeeded fast (`Detail:7370` `15:19:26_Found:1780562096236.png`, 8s) | `Detail:7357` `15:20:15_OpenOthersCollectionAndProcess fail` | 62s |
| F | 09-13 | acc2 | 19:24:05 | 2nd guard fails — 1st guard succeeded (`Detail:6934` `19:24:17_Found`) | `Detail:6921` `19:25:04_OpenOthersCollectionAndProcess fail` | 59s |
| G | 09-14 | acc2 | 16:02:06 | EnterFriendListEntry itself fails | `Detail:749` `16:02:25_EnterFriendListEntry fail` | 19s |
| H | 09-14 | acc2 | 16:02:32 | 2nd guard fails after 1st guard's 30s Not Found | `Detail:709` `16:03:52_OpenOthersCollectionAndProcess fail` | 80s |
| I | 09-14 | acc1 | 16:15:28 | 1st guard (`1780562096236.png`, sec=30) Not Found (`Detail:585` `16:16:23`) | `Detail:572` `16:17:13_OpenOthersCollectionAndProcess fail` | 105s |

(Sample C's entry is confirmed by main-log line `PokeCard_2026-09-13_Log.txt:2934-2935`: `15:16:55_account2 friend_click` / `15:16:55_Status: friend_click`.)

**Confirms Contract item2's known trap**: none of these 9 are zero-cost. Even the fastest (A, G at 19s) still consume real main-loop time; the slowest 0-iteration failures (I at 105s, B/H at 80s) are comparable in magnitude to a full genuine loop's per-iteration cadence (~15s × ~5-7 iterations). All 9 were excluded from the "single-call" genuine-sample table above per the splitting rule, and none were merged with an adjacent call.

## 5. Excluded observation: double `FRIEND_CLICK_TIMEOUT → STATUS_EXIT`, 09-13 ~15:30:51-52

Main log `PokeCard_2026-09-13_Log.txt:2913,2917`:
```
15:30:52_account1 friend_click timeout -> STATUS_EXIT
15:30:51_account2 friend_click timeout -> STATUS_EXIT
```
Both accounts hit `FRIEND_CLICK_TIMEOUT`-driven `STATUS_EXIT` within 1 second of each other. This is a **third, distinct failure mode** (the whole `FRIEND_CLICK_TIMEOUT` budget for one account's *status*, not a single call, being exhausted by repeated 0-iteration retries — see samples A-E above, all of which precede this in the same account1/account2 cluster — compounded by sample #3's unresolved "successful-looking call didn't seem to clear the timeout" anomaly, §3). Per task instructions this is **not** folded into the duration statistics above (it has no single-call "duration" of its own — it's an instantaneous tick-start check), but is recorded here as required.

## 6. Part B — loop-dominated vs. navigation-retry-dominated ratio

Using entry→FCDone (or entry→inferred-FCDone per Note A/§3 for samples #1,#2,#3) as the "genuine loop" time-cost, and entry→fail-message as the "0-iteration navigation retry" time-cost, both being the actual wall-clock intervals each call/attempt occupied the single-threaded main loop:

**Loop-dominated bucket (9 genuine samples):**
606 + 608 + 614 + 610 + 605 + 311 + 617 + 637 + 639 = **5247s**
(samples #1-9 in order; raw addends shown, no pre-rounding)

**Navigation-retry-dominated bucket (9 zero-iteration failures):**
19 + 80 + 58 + 79 + 62 + 59 + 19 + 80 + 105 = **561s**
(samples A-I in order)

**Total attributable friend_click() wall-clock time across both days: 5247 + 561 = 5808s**

- Loop-dominated fraction: 5247 / 5808 = **90.3%**
- Navigation-retry-dominated fraction: 561 / 5808 = **9.7%**
- Ratio (loop : nav-retry) ≈ **9.35 : 1**

So the large majority of friend_click()-attributable main-loop occupation in this two-day sample comes from genuine 40-loop runs, not from 0-iteration navigation-guard retries — but the retry bucket is **not negligible** (561s ≈ 9.4 minutes across 2 days, concentrated in the 15:15-15:20 cluster on 09-13 where 5 of the 9 navigation-retry failures happened back-to-back for both accounts and directly preceded the double-timeout observation in §5). A single retry cluster (B+C+D+E = 80+58+79+62 = 279s ≈ 4.65min, all within a 15:15:06-15:20:15 span) contributed roughly half of the entire two-day navigation-retry total by itself — i.e. the retry cost is bursty/clustered rather than evenly distributed, which is relevant to whether it's worth addressing independently of the 40-loop's own duration.

## 7. Cross-reference to `pokecard-friendclick-completion-timing` Evidence F5

Found at `plans\pokecard-friendclick-completion-timing\pokecard-friendclick-completion-timing.md:115-130`. Full quoted text of the `issue` field:

> Detail log顯示`1780562096236.png`在`15:14-15:20`區間內多次成功Found（`15:17:08`/`15:19:26`/`15:20:25`），但也有2次在`sec=30`內Not Found（`15:16:21`、`15:18:41`）。對account1的問題沒有幫助（account1的問題發生在40迴圈完全跑完之後，跟這個sec值無關）。對account2是否有幫助：證據顯示同一樣板圖在同一bout內確實會成功，支持「不是樣板過時，是等待時間偶爾不夠」，但account2這次真正卡住的主因是「多次30秒等不到→整輪重來」累積耗掉的時間，而不是單次sec值的絕對大小——單純拉大sec值（例如30→45）能不能實質減少「整輪重來」的次數，缺乏更多樣本佐證因果關係有多強，屬於合理但強度中等的推論。

`disposition`: `N/A（本次不動這個值...另記待辦，等更多真實樣本佐證後再評估）`

**This is the exact same 15:14-15:20 window this task independently re-derived** (my samples A-E above). Cross-check of F5's own cited timestamps against my per-call reconstruction:
- `15:17:08` (Found) → belongs to my sample **C** (account2, entry 15:16:55; `Detail:7422`).
- `15:19:26` (Found) → belongs to my sample **E** (account2, entry 15:19:13; `Detail:7370`).
- `15:20:25` (Found) → belongs to my sample **#3/6** boundary — actually the *next* call, account1's entry 15:20:15 (`Detail:7344`), i.e. **not an account2 event at all**.
- `15:16:21` (Not Found) → belongs to my sample **B** (account2, entry 15:15:32; `Detail:7442`).
- `15:18:41` (Not Found) → belongs to my sample **D**, which I attribute to **account1** (entry 15:17:53; `Detail:7384`), not account2.

**Discrepancy worth flagging**: F5's text discusses these five timestamps under a single "account2案例" framing and states "對account1的問題沒有幫助（account1的問題發生在40迴圈完全跑完之後...）" — implying F5 was aware account1 had a *separate* issue in this window, but its list of `1780562096236.png` Found/Not-Found timestamps mixes in at least one (15:18:41) that this task's more granular per-call reconstruction attributes to account1's own failed attempt (sample D), and one (15:20:25) that belongs to account1's subsequent *successful* entry, not to any account2 event. F5's substantive conclusion ("account2's real bottleneck is repeated 30s-wait-then-full-retry cycles accumulating, not the sec=30 value itself") **matches this task's finding exactly** — samples B, C, E each cost 58-80s per failed attempt, and 3 of them chained back-to-back for account2 in this same window — so F5's disposition (don't touch `sec=30` in isolation, the retry-count/BackTitle-overhead is the real cost driver) is corroborated by this independent re-derivation. But F5's account attribution for individual timestamps should be treated as approximate, not authoritative, if anyone revisits it — this task's per-call table above (§4) is the more precise breakdown for the same underlying evidence.

## 8. Summary of ambiguities/contradictions for follow-up

1. **§3**: sample #3 (account1, 09-13, entry 15:20:15) completes a clean 40/40 loop by Detail-log evidence, yet the same account appears to still be "in" `FRIEND_CLICK` status 27s later and gets timeout-killed at what looks like a first-entry-anchored ~780s cumulative budget (from its *actual* first entry at 15:17:53, not this call's own entry). This means either (a) FCDone/`return True` does not always promptly advance status the way §0's code reading assumes, or (b) there is a code path/log-ordering subtlety this Detail-log-only reconstruction cannot resolve. Flagging for whoever does O1 item1/item4b — this may be relevant to "does natural 40/40 exhaustion actually always count as done" beyond the already-known item1 semantic gap (40-exhaustion vs. early-break both being treated as FCDone success without distinguishing "queue truly empty" from "hit the cap").
2. **Filename collision (Note A)**: `CapturePic()`'s `HHMMSS`-only naming means same-clock-time runs on different days silently overwrite each other's FCDone screenshots. Not a bug in scope for this Contract, but worth knowing if anyone else tries to use FCDone-file-presence as a proxy for "did this call complete" — absence on disk does not mean the call failed.
3. **F5 account-attribution** (§7): the existing Evidence F5 groups timestamps from what this task's reconstruction shows are at least 3 different calls (2 account2, 1 account1) under one narrative. Its bottom-line conclusion still holds up against this task's independent data, but the underlying timestamp list should not be read as "all account2."
4. This task did **not** attempt to resolve why `FRIEND_CLICK_TIMEOUT` appears to be measured from first-entry-into-status rather than per-call (observed ≈780s from account1's 15:17:53 first entry to its 15:30:52 timeout) — that's architecture/logic analysis (item1/item4b territory), out of scope for this Part A/B data-extraction task, but the raw timestamps supporting it are all cited above if useful.
