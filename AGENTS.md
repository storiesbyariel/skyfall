# Skyfall Local working agreement

**One active task at a time.** Use the fork branch `local-control` as the base. Keep [the vision](docs/SKYFALL-VISION.md) as background. Future milestones are not an implementation queue.

## Current task · NAV-01

**Prove that a spoken destination resolves correctly before opening a browser.**

Add a small offline regression check for the real `parseOpenURL` function in `swift/Sources/SkyfallCore/URLs.swift`. Change only files under `scripts/local/navigation/`. Use a Swift `main.swift` and a shell runner named `check.sh`. Compile the production file together with the test file using `swiftc` and a temporary output directory. No dependencies, mock parser, network, application launch or model download.

- Check an explicit site address, a known site name, a spoken “dot”, and an explicit browser override.
- Check an invented name without a domain, a deceptive lookalike and a dictation phrase. Never treat a lookalike as the known site. Use synthetic inputs.
- Print each failing case, an overall count and a failing exit code on any mismatch. If the compiler is missing, report the missing prerequisite and exit nonzero.
- Run `bash -n scripts/local/navigation/check.sh`, `bash scripts/local/navigation/check.sh` and `git diff --check`. Record actual results. If a case fails, report the failing example for review and leave application code alone.

**Finish line** — review one diff, rerun the check on the Mac and record the result before choosing another task. This check covers URL routing only. Tab switching, audio and permissions require separate Mac tests.

## Repeatable workflow

1. The planner defines one outcome, allowed files and acceptance checks here. Use a stronger model for ambiguous design or security decisions.
2. Give one implementation task to a smaller coding model when available. Use a single attempt and a focused diff. Escalate a concrete blocker with the smallest reproducer. Avoid parallel tasks and unrelated cleanup.
3. Cloud work uses synthetic data and source only. Keep app signing, permissions, model files, device access and live testing on the Mac. Preserve the existing safety checks and outbound policy.
4. Report what changed, what passed, what remains unverified and one next decision. Review against `local-control`. No automatic merge, release or deployment.
5. After acceptance, replace the current task with one new task. Stop when there is no approved next task.
