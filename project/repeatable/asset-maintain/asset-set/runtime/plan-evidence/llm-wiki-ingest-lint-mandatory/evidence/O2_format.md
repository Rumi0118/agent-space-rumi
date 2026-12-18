$ sed -n "54p;55p;56p;57p" CLAUDE.md
$
> **M-eM-<M-7M-eM-^HM-6**M-oM-<M-^ZM-fM-/M-^OM-fM-,M-! ingest M-eM-.M-^LM-fM-^HM-^PM-eM->M-^LM-eM-?M-^EM-iM- M-^HM-gM-+M
$
4. **Report** a final summary: N files ingested, M pages created, P pages updated, Q contradictions flagged.$
$ cmp expected_claude_line <(sed -n 55p CLAUDE.md)
CLAUDE_LINE_OK
$ cmp <(sed -n 578p TODO.md) expected_title
TITLE_OK
date: 2026-10-15 vs 2026-10-15
hash: 4ce54e6 vs 4ce54e6
NORM_EQ
[x]=24 (expect 24) [ ]=72 (expect 72)
