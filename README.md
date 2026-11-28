# Harbor RL Submission — Kaviya Shree (@kaviyashree0603)

> **Status:** Starter task implemented and locally validated. Harbor baseline/ablation runs, genuine Harbor trajectories, AI-tool transcript, and Loom walkthrough are still pending. Do not report local checks as Harbor trial results.

## Task summary
Repair a CSV payment reconciliation CLI with three deliberately introduced defects:
1. **Easy — CLI argument handling:** read the supplied CSV path and reject invalid usage.
2. **Medium — status and money handling:** exclude PENDING, count FAILED, and calculate VALID totals with decimal arithmetic.
3. **Hard — duplicate resolution:** keep the latest timezone-aware timestamp for each transaction ID; for equal instants, keep the later CSV row.

## Local validation
See [LOCAL_VALIDATION.md](LOCAL_VALIDATION.md). The reference solution passed all three local verifier checks (reward 1.00); the fixed-output hack failed all three (reward 0.00). These were local shell/Python checks, **not Harbor runs**.

## Required Harbor evidence — not yet produced
- Baseline and one controlled ablation run, each with three trials.
- Actual Harbor `result.json` and `trajectory.json` artifacts.
- Calibration scores for nop, oracle, partial oracle, and hack.
- Advantage calculations based on actual trial rewards.
- AI coding tool/model transcript from the tool actually used.
- An actual under-5-minute Loom walkthrough URL.

## Ablation and advantage table
Fill only after running the jobs in Harbor. For each run and reward type:

`advantage_i = trial_reward_i - mean(trial_rewards_for_that_run)`

| Run | Change | Trial 1 | Trial 2 | Trial 3 | Mean | Advantages (T1,T2,T3) |
|---|---|---:|---:|---:|---:|---|
| Baseline | Original task | TODO | TODO | TODO | TODO | TODO |
| Ablation | One controlled change; document it | TODO | TODO | TODO | TODO | TODO |

## Reward design
The verifier uses weights 0.20, 0.30, and 0.50 for the basic CLI contract, status/decimal behavior, and timestamp-aware deduplication respectively. It includes generated input so a fixed-output stub cannot pass by memorizing one fixture.

## Loom walkthrough
- URL: TODO — add a real recording link after recording the walkthrough.

## AI workflow
- Tool/model: TODO — identify the actual tool and model used.
- Transcript: add the real exported transcript under `ai_transcripts/`.
