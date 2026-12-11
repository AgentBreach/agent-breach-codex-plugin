## Security checks (Agent Breach plugin)

- After you modify source code in this repository, use the Agent Breach `code-scan` skill on the changed files before you finish, and report which absec engines ran and which were `not_assessed`.
- Treat code findings marked `needs_runtime_proof` as suspicions. Offer the `prove` skill only when there is a deployed URL I am authorized to test; never start a scan yourself.
