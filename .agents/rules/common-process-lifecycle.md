---
trigger: always_on
---
# Process Lifecycle & Background Execution Guardrails

## 1. Zero Orphan Background Processes (CRITICAL)
- NEVER leave background processes (e.g. `python3 -m http.server`, headless browser instances, background daemons) running indefinitely after testing or verification completes.
- Before concluding any turn or task, inspect all spawned processes and tasks. If a task or process was started for temporary verification or builds, terminate it immediately using `manage_task(kill)` and corresponding process cleanup (`pkill`).

## 2. No Hidden / Invisible Audio or Video Playback in Background
- NEVER open headless web browsers (Chrome, Edge, Safari, Playwright headless) or background media players that load live video or audio streams.
- Audio playback from headless background instances confuses the user, as audio sounds from the machine speakers without any visible window or UI controls.
- When validating media playback:
  - Use headless browsers with audio muted (`--mute-audio` flag) or pause media immediately after state verification.
  - Close and kill the browser instance and any local testing web servers as soon as verification screenshots or logs are collected. Never leave them running as daemons.

## 3. Mandatory Post-Execution Cleanup Protocol
At the end of any multi-step task involving servers or browsers:
1. Identify all running child tasks with `manage_task(action: 'list')`.
2. Terminate all test servers and browser tasks with `manage_task(action: 'kill')`.
3. Verify clean system state with `ps aux`.
