# AGENTS.md — Multi-Model Orchestration Guide

This file describes the agent routing strategy for this project. It is referenced by `CLAUDE.md`.

---

## Provider Priority

**Always prefer Antigravity first** (cheaper). Fall back to `claudeAgent` only on rate limit, quota exhaustion, or session failure.

---

## Model Routing Table

| Role | Primary (Antigravity) | Fallback (claudeAgent) |
|---|---|---|
| 🧠 **Planning** | `claude-sonnet-4-6` | `claude-sonnet-5-5` |
| ⚙️ **Code Execution** | `gemini-4-hydrogen` | *(stays Antigravity — no equivalent)* |
| 🔍 **Search / Exploration / Queries** | `gemini-3.8-flash` | *(stays Antigravity — no equivalent)* |
| 🔒 **Error Verification (double-fail or stuck)** | `claude-opus-4-6-thinking` | `claude-opus-5-5` |

---

## Routing Logic

```
Plan task
  → route via claude-sonnet-4-6 (Antigravity)
  → if Antigravity session fails → claude-sonnet-5-5 (claudeAgent)

Code execution / implementation
  → route via gemini-4-hydrogen (Antigravity)
  → if same error occurs twice → escalate to Opus for verification first

Search / explore / queries
  → route via gemini-3.8-flash (Antigravity)

Error occurs twice OR plan is stuck / unclear
  → verify with claude-opus-4-6-thinking (Antigravity)
  → if Antigravity unavailable → claude-opus-5-5 (claudeAgent)
  → after verification, re-plan and retry
```

---

## Fallback Triggers

A fallback to `claudeAgent` is activated when:
- ❌ Antigravity returns a session open failure
- ❌ Rate limit or quota is hit on Antigravity
- ❌ The same error occurs a **second time** on the primary model

When a fallback fires, the coordinator **remembers** the failure time and returns to Antigravity once the quota window is expected to have reset.

---

## Antigravity Model Reference

| Model ID | Label | Thought Levels |
|---|---|---|
| `claude-sonnet-4-6` | Claude Sonnet 4.6 (Thinking) | low / medium / high |
| `gemini-4-hydrogen` | Gemini 4 Hydrogen | low / medium / high / xhigh |
| `gemini-3.8-flash` | Gemini 3.8 Flash | low / medium / high |
| `claude-opus-4-6-thinking` | Claude Opus 4.6 (Thinking) | low / medium / high |

---

## claudeAgent Fallback Model Reference

| Model ID | Label |
|---|---|
| `claude-sonnet-5-5` | Claude Sonnet 5.5 |
| `claude-opus-5-5` | Claude Opus 5.5 |

---

## Notes

- The coordinator (planning) model is always the **current active model** in this thread (`claude-sonnet-4-6` on Antigravity).
- All delegated tasks are routed via `delegate_task` with explicit `target.providerInstanceId` and `target.model`.
- Gemini models have no claudeAgent equivalent — they always run on Antigravity.
- Verification (Opus) is only invoked on a **double failure** or when the plan is explicitly unclear.
