# Fixture: grep output contains text

```reverify
check: grep alpha world/data.txt
still-true-if: contains alpha beta
```
