---
name: feedback-respond-in-chinese-default
description: "User's default reply language is Chinese (Traditional/中文); do not drift into English even when tool output, code, or internal reasoning is in English."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: fc9609cc-b13a-4c7b-91f9-aa819f7c36ba
  modified: 2026-09-02T06:52:44.215Z
---

Always reply to the user in Chinese (中文) by default, regardless of what language surrounding tool output, file content, code, or commit messages are in.

**Why:** On 2026-09-02 the user had to ask for Chinese replies 8 separate times in one day before it was explicitly called out. The pattern: sessions that involve a lot of English-heavy technical work (reading English code/scripts, English git commit messages, English error messages) tend to drag the reply language into English too, even though the user's own messages are in Chinese and the expectation is a Chinese reply.

**How to apply:** Default every user-facing reply to Chinese. English is fine *inside* artifacts that are inherently English by convention (code, commit messages, file paths, tool/API names, quoted error text) — but the prose wrapped around them (explanations, summaries, questions, status updates) should be Chinese unless the user is actively writing to me in English for that turn. If a long session drifts into heavy English-source-material territory (debugging a foreign script, reading English docs), treat that as a higher-risk moment to double check the reply is still in Chinese, not a reason to switch.
