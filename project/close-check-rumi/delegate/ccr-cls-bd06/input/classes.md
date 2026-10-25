# Classes for one piece of remaining work

A piece is one thing the item still has to do (a numbered step, a bullet under a
"to do" / "not done yet" list, or a sentence in State Tracker naming open work).
Skip work the item says is already done.

| class | use it when |
|---|---|
| script | Fixed rules, no judgement; the result can be compared row by row with an expected output (e.g. a Python function, a counting or listing script). |
| local-ai | Reads a lot of text but only extracts, classifies or copies into a fixed shape, no judgement; the result can be checked for format and source only. |
| keep-claude | Needs judgement or a decision by the user, touches security or permissions, edits a governed SKILL / README / command text, integrates a report, or checks a visual result. |
| leave | Already done by an existing script. |

Rules:
- A script never decides a changing action (commit, push, delete, archive); it may only list or suggest.
- If one piece has a mechanical half and a judgement half, write two rows.
- For script and local-ai rows, the task column names ONE behaviour a small model can finish alone,
  starting with a verb (for example: "Write a Python function that counts bytes and lines of each item file").
