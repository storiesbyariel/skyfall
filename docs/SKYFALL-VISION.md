# Skyfall Local

**One voice request, one verifiable result.** The assistant should understand what is already open, choose the least disruptive action and stop when the goal is met. The MacBook Air is the first place this must work.

[Current task and working agreement](../AGENTS.md)

## What success feels like

| Request | Expected behavior |
| --- | --- |
| “Open LinkedIn” | Focus an identifiable existing Safari tab. Otherwise open the known site once. |
| “Open Quasar Bloom” | Check local apps and available tabs. Offer a confirmed search if the destination stays unclear. Never invent a domain. |
| “Dictate open LinkedIn” | Insert the words in the focused editable field. Never navigate, submit or change focus. |
| “Check prices on the latest Mac Studio” | Preview the implied search. After approval, gather comparable configurations and report dated sources. |
| “Stop” | Cancel pending steps and leave the user in control. A stale result cannot restart the task. |

These are product goals. Passing a parser test alone does not demonstrate them on a live desktop.

## Direction, in order

1. **Reliable navigation on the Air.** Test spoken variations and unfamiliar destinations. Track correct destination, duplicate tabs, unnecessary prompts and time to a verified result. Grow the synthetic suite toward 100 tasks as real failures reveal new categories.
2. **Local context and recovery.** Read the focused field, front app and relevant windows on demand. Refresh after an action, check the result and stop on repeated failure. Use accessibility events first and request visual evidence when needed. Keep observations short-lived. Remember a destination only with explicit approval and a way to forget it.
3. **Faster interaction.** Prepare reversible work while speech is in progress. Measure latency, memory and battery use on the Air before increasing capture frequency. Preserve interruption, guidance and a compact status bar.
4. **Optional background work.** A Mac mini can accept authenticated, scoped jobs while the Air remains usable offline. Isolate jobs from hosted services, apply resource limits and make cancellation and approval visible. A separate desktop worker is optional.
5. **Optional phone access.** Prove one harmless task through iPhone Mirroring on a dedicated test phone. Check session expiry and locked-device behavior. Stop if the screen cannot be verified. A future companion app could receive approvals.

## Boundaries

Keep runtime speech and inference local by default. Cloud development uses reviewed source and synthetic examples. Keep recordings, screen contents, account details, signing keys and personal logs off the public fork. Browser searches disclose the query to the provider. Explicit search commands can proceed directly, while inferred searches need a preview and approval.

The planner proposes actions. The executor checks permissions, current focus, cancellation and the exact action before acting. Require review for sends, purchases and destructive operations. Leave credentials and financial transfers to the user. No milestone here authorizes remote access or broader permissions.
