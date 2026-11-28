# Harbor RL Submission — Kaviya Shree (@kaviyashree0603)

> **Submission status:** Starter project. Replace every `TODO` with evidence from your own Harbor runs before submitting. Do not claim trials, trajectories, transcripts, or a Loom recording that you have not actually produced.

## 1. Loom Walkthrough Video
- **Video URL:** TODO — add your unedited, under-5-minute walkthrough link.

## 2. Task & Calibration Summary
- **Bug 1 (Easy):** The CLI must accept exactly one input CSV path and handle missing/invalid arguments cleanly.
- **Bug 2 (Medium):** Only final `VALID` transactions contribute to the amount and count; `FAILED` rows are counted separately and `PENDING` rows are excluded. Monetary values must be calculated exactly to cents.
- **Bug 3 (Hard):** Duplicate transaction IDs must be resolved by keeping the row with the latest timezone-aware timestamp; timestamps must be compared as instants, not as text.
- **Calibration scores:** `nop` = TODO | `oracle` = TODO | partial oracle = TODO | `hack.sh` = TODO.

## 3. Ablation & RL Advantage Table (`terminus-2`, k=3)

Fill this table from your actual `result.json` files. Binary reward is 1 only when all required checks pass. Dense reward is the weighted sum emitted by the verifier.

| Run | Change tested | Trial 1 (Binary / Dense) | Trial 2 (Binary / Dense) | Trial 3 (Binary / Dense) | Mean Binary | Mean Dense | Binary advantages (T1,T2,T3) | Dense advantages (T1,T2,T3) |
|---|---|---|---|---|---:|---:|---|---|
| Run 1: Baseline | Original task | TODO | TODO | TODO | TODO | TODO | TODO | TODO |
| Run 2: Ablation | TODO — one controlled change only | TODO | TODO | TODO | TODO | TODO | TODO | TODO |

**Calculation:** For each run and reward type, `advantage_i = trial_reward_i - mean(trial_rewards)`. Calculate each run's mean separately.

## 4. Trajectory Forensics
- **Run 1 failure:** TODO — cite the exact command/action from a real failed `trajectory.json` and explain what it missed.
- **Ablation hypothesis and result:** TODO — identify the single change, explain why it might help, and compare the actual Run 2 trajectory.

## 5. Dense Reward & Anti-Cheat Design
- **Dense weights:** Bug 1 = `0.20`, Bug 2 = `0.30`, Bug 3 = `0.50`. The hard edge-case check receives the largest share because it tests timestamp normalization and deduplication.
- **How the hack is blocked:** `hack.sh` prints a fixed JSON response regardless of input. The verifier supplies several different CSVs, including a generated dataset, and checks each result against the expected output.
- **Remaining risk:** A more capable agent might recognize the verifier's input patterns or exploit an implementation assumption. Further hardening could use broader randomized/property-based cases, adversarial timestamp formats, and independent reference calculations.

## 6. AI Tool Workflow
- **AI tool and model used:** TODO — name the tool/model you actually used.
- **Prompt-leakage prevention:** The task instruction states the input/output contract and business rules but does not reveal bug locations or implementation details. Record how your workflow kept hidden tests and the reference fix separate from the agent-facing task.
