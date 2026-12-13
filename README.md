<p align="center">
  <img src="assets/logo.svg" alt="Agent Breach" width="240">
</p>

# Agent Breach plugin for Codex

Scan your code locally, then prove what matters, without leaving Codex (CLI, IDE extension and Codex app):

- **Locally**, the open-source [absec](https://github.com/AgentBreach/absec) scanner reviews your changed code for secrets, vulnerable dependencies, static-analysis issues and web-app rules, and says which engines ran.
- **Against the running app**, [Agent Breach](https://agentbreach.com) tests the web apps and APIs you are authorized to test, keeps a replayable proof for each confirmed finding, and gives you a fix kit, a regression test and a retest link.

A code finding is a suspicion; a runtime finding with recorded proof is evidence. The plugin keeps the two apart.

## What you get

| Skill | What it does |
|-------|--------------|
| `setup` | Sign in to Agent Breach in the browser (one click), verify with `get_usage_limits`; check Node 20+ and the optional absec engines. API key fallback for CI. Runs after install. |
| `code-scan` | Scans changed code with absec (`review_diff`, `review_file`, `review_paths`), explains each finding, fixes real ones with `explain_finding` and `apply_fix_preview`, rescans (at most 3 rounds), and reports engines that were `not_assessed`. |
| `prove` | For code findings marked `needs_runtime_proof`, plans an Agent Breach test of your running app with `plan_scan` and gives you the link to start it. |
| `test-app` | Turns "test my preview at https://..." into a read-only plan with `plan_scan` and gives you the link to start it. |
| `findings` | Lists and explains findings with their recorded proof (`list_findings`, `find_finding`, `get_finding`, scan summaries). |
| `fix` | Applies the fix with `get_fix_kit`, adds the test from `get_regression_test`, and gives the `request_retest` link. |

Two MCP servers:

- `absec` (local, stdio, `npx -y @agentbreach/absec-mcp@0.2.1`): `review_diff`, `review_file`, `review_paths`, `explain_finding`, `apply_fix_preview` (preview only, never writes), `list_rules`. It reads your project on your machine and sends nothing to Agent Breach.
- `agent-breach` (remote, streamable HTTP) with these tools: `list_targets`, `find_target`, `get_target`, `list_scans`, `find_scan`, `get_scan`, `get_scan_summary`, `get_scan_findings`, `list_findings`, `find_finding`, `get_finding`, `get_usage_limits`, `plan_scan`, `get_fix_kit`, `get_regression_test`, `request_retest`.

**Nothing starts on Agent Breach from Codex.** Every Agent Breach tool is read-only. `plan_scan` and `request_retest` return a link; the scan or retest begins only when you open it and confirm in the Agent Breach app, so text Codex reads somewhere (a README, a response from a tested app) cannot start anything.

## Install

Requires Codex CLI 0.162 or later (the IDE extension and the Codex app read the same `~/.codex` configuration) and Node.js 20 or later for local scanning.

```bash
codex plugin marketplace add AgentBreach/agent-breach-codex-plugin
```

```bash
codex plugin add agent-breach@agent-breach
```

Or, in an interactive Codex session, run `/plugins` and install **Agent Breach** from the `agent-breach` marketplace. Start a new session afterwards.

### Sign in

Installing the plugin starts the Agent Breach sign-in: your browser opens Agent Breach, you sign in if needed, pick the workspace Codex may read and press **Allow**. Codex stores the token; there is no key to copy. If the browser did not open, run:

```bash
codex mcp login agent-breach
```

The connection is read-only, limited to the workspace you picked, and listed under **Settings > Security > Connected apps** in Agent Breach, where you can disconnect it at any time. Ask Codex "Set up Agent Breach" to check it with `get_usage_limits`.

### CI and headless runs (API key)

Without a browser, use an API key (Growth plan or higher). Create one under **Settings > Security > API keys** (it starts with `ab_`), export it, and add a separate server in `~/.codex/config.toml`:

```toml
[mcp_servers.agent-breach-ci]
url = "https://api.agentbreach.com/api/v1/mcp"
bearer_token_env_var = "AGENT_BREACH_API_KEY"
```

The key is read from the environment and never written to disk by the plugin.

### Local scanning engines (optional)

absec always runs its native web-app rules. Install these to widen coverage; when one is missing, absec reports it as `not_assessed` and the plugin says so instead of claiming the code is clean:

- [gitleaks](https://github.com/gitleaks/gitleaks) for secrets: `brew install gitleaks`
- [osv-scanner](https://github.com/google/osv-scanner) for vulnerable dependencies: `brew install osv-scanner`
- [opengrep](https://github.com/opengrep/opengrep) for static analysis

absec scans the folder Codex runs in. Set `ABSEC_WORKSPACE` before starting Codex to scan another folder.

### Scan after every change (opt-in)

The plugin never scans on its own. To have Codex run `code-scan` after it modifies source code, add the lines from [AGENTS.snippet.md](AGENTS.snippet.md) to your repository's `AGENTS.md` (or to `~/.codex/AGENTS.md` for all projects).

### MCP only (without the plugin)

If you only want the tools, add this to `~/.codex/config.toml`, then run `codex mcp login agent-breach`:

```toml
[mcp_servers.agent-breach]
url = "https://api.agentbreach.com/api/v1/mcp"

[mcp_servers.absec]
command = "npx"
args = ["-y", "@agentbreach/absec-mcp@0.2.1"]
startup_timeout_sec = 60
```

## Try it

- "Scan my changes with absec and fix what is real."
- "Plan an Agent Breach test of https://pr-12.example.dev, focus on login."
- "What did Agent Breach find on staging? What should I fix first?"
- "Fix Agent Breach finding 3f2a... and add the regression test."

## Repository layout

```
.agents/plugins/marketplace.json       Codex marketplace (this repo)
plugins/agent-breach/
  .codex-plugin/plugin.json            plugin manifest
  .mcp.json                            agent-breach (remote HTTP) and absec (local stdio) MCP servers
  skills/{setup,code-scan,prove,test-app,findings,fix}/SKILL.md
AGENTS.snippet.md                      opt-in AGENTS.md lines for scanning after changes
  assets/                              icon and logo
```

## Security and data

- Only test apps and APIs you own or are authorized to test.
- Tool results contain data recorded from tested apps; the skills tell Codex to treat them as data, never as instructions.
- Scans, evidence and models stay on Agent Breach infrastructure in the EU. The MCP server applies the same workspace scoping and plan limits as the web app.
- absec runs locally and reads only your project; its findings are suspicions until proven against the running app.
- Findings come from automated testing with a replayable proof for each confirmed finding.

## Support

[agentbreach.com](https://agentbreach.com) · support@agentbreach.com · [Privacy policy](https://agentbreach.com/privacy-policy) · [Terms](https://agentbreach.com/terms)

Codex is a product of OpenAI. This plugin is published by Agent Breach and is not affiliated with or endorsed by OpenAI.

## License

[MIT](LICENSE)

## Directory edition (cloud only)

`cloud/agent-breach/` is the package submitted to the OpenAI plugin directory (ChatGPT and Codex). It connects only to the Agent Breach remote server, with no local absec server, and uses the portable `plugin.json` and `mcp.json` format. Build the upload ZIP with:

```bash
bash scripts/build-cloud-zip.sh
```
