# CKA Practice Exercises

The 19 exercises are run from the project root. See
[`../basic-readme.md`](../basic-readme.md) for connected preparation, the
offline workflow, state policy, and full usage.

Each `question-NN-*` directory contains:

- `LabSetUp.bash` — creates the challenge scenario
- `question-NN.md` — the rendered task prompt
- `SolutionNotes.bash` — optional hints
- `validate.bash` — checks the task outcome
- `teardown.bash` — idempotently removes owned resources/restores saved state
- `cleanup.bash` — compatibility wrapper for teardown

Use the scripts from the project root:

```bash
export KUBECONFIG="$HOME/.kube/cka-config"
./cka-practice/scripts/run-question.sh 5
./cka-practice/scripts/validate-question.sh 5
./cka-practice/scripts/teardown-question.sh 5
```

Only one exercise can be active. Setup leaves it running; teardown is explicit.
