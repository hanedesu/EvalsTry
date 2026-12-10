## Eval Results

> Timestamp: 2026-12-08T07:21:15.085Z

### checklist-skill [gpt-6-luna] (C:\workspace\EvalsTry\evals\eval-sample-cli\checklist.eval.yaml)

作業メモからのチェックリスト作成とスキルの自動起動を評価する。

> **Environment**: 1 file · 1 skill

| Stimulus | Environment | Skills | Graders | Pass Rate | pass@k | pass^k | Duration (median) | Tokens (median) | Estimated agent cost (USD, total) [^s1-1] | Turns (median) | Tool Calls (median) | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| work-memo-to-checklist | <details><summary>1 file · 1 skill</summary>Files: `fixtures/checklist/memo.md` → `memo.md`<br/>Skills: `../../.github/skills/eval-sample`</details> | `eval-sample` (3×) | ✅ checklist-skill-activated 3/3<br>✅ markdown-checkbox 3/3<br>✅ checklist-quality 3/3 | 3/3 | 100.0% | 100.0% | 19.6s | 65,511 | $0.004644 | 5 | <details><summary>5 calls (median)</summary>total across 3 trials: view: 7, skill: 3, apply_patch: 3, glob: 2</details> | ✅ |

[^s1-1]: Estimated from token usage at standard Copilot model list prices; excludes account, routing, or billing discounts.


> Model: gpt-6-luna | Judge: gpt-6-luna | Executor: copilot-sdk

---

### checklist-skill [claude-haiku-5.5] (C:\workspace\EvalsTry\evals\eval-sample-cli\checklist.eval.yaml)

作業メモからのチェックリスト作成とスキルの自動起動を評価する。

> **Environment**: 1 file · 1 skill

| Stimulus | Environment | Skills | Graders | Pass Rate | pass@k | pass^k | Duration (median) | Tokens (median) | Estimated agent cost (USD, total) [^s2-1] | Turns (median) | Tool Calls (median) | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| work-memo-to-checklist | <details><summary>1 file · 1 skill</summary>Files: `fixtures/checklist/memo.md` → `memo.md`<br/>Skills: `../../.github/skills/eval-sample`</details> | `eval-sample` (3×) | ✅ checklist-skill-activated 3/3<br>✅ markdown-checkbox 3/3<br>✅ checklist-quality 3/3 | 3/3 | 100.0% | 100.0% | 19.1s | 111,687 | $0.009050 | 5 | <details><summary>4 calls (median)</summary>total across 3 trials: skill: 3, glob: 3, view: 3, create: 3</details> | ✅ |

[^s2-1]: Estimated from token usage at standard Copilot model list prices; excludes account, routing, or billing discounts.


> Model: claude-haiku-5.5 | Judge: gpt-6-luna | Executor: copilot-sdk
