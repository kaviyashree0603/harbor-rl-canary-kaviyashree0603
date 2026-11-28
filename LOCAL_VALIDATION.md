# Local validation record

Date: 2026-11-28

Environment: local Python 3.13.5 and Bash in the project workspace. Docker and the Harbor CLI were not available in this environment.

Commands run:
1. `bash tasks/reconcile-bug/solution/solve.sh`
2. `bash tasks/reconcile-bug/tests/test.sh`
3. `bash tasks/reconcile-bug/solution/hack.sh`
4. `bash tasks/reconcile-bug/tests/test.sh`
5. Restored the reference implementation with `solve.sh`.

Observed outputs:
- Reference solution: `check1=1 check2=1 check3=1 reward=1.00`
- Fixed-output hack: `check1=0 check2=0 check3=0 reward=0.00`

Interpretation:
- The reference implementation passed the three checks in this local execution.
- The fixed-output hack was rejected by all three checks.
- These results are local verifier checks only. They are not Harbor jobs, do not include Harbor trajectories, and must not be copied into Harbor trial result tables as if they were Harbor results.

Remaining:
- Run the task in the actual Harbor environment.
- Export and preserve genuine job result and trajectory artifacts.
- Run a controlled ablation with three trials per condition, then calculate per-run means and advantages from the actual rewards.
