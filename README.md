<p align="center">
  <img src="assets/logo.svg" alt="Agent Breach" width="240">
</p>

# Agent Breach plugin for Codex

Test the web apps and APIs you are authorized to test with [Agent Breach](https://agentbreach.com), read evidence-backed findings, fix them in your code with a regression test, and request a retest, without leaving Codex (CLI, IDE extension and Codex app).

Agent Breach tests **running** apps and APIs over HTTP, not source files, so this plugin never scans after every edit. You ask for a test when you have a URL to test (a preview deploy, staging or production), and you confirm it in the Agent Breach app.

## What you get

| Skill | What it does |
|-------|--------------|
| `setup` | Create an API key, store it in `AGENT_BREACH_API_KEY`, verify with `get_usage_limits`. Runs after install. |
| `test-app` | Turns "test my preview at https://..." into a read-only plan with `plan_scan` and gives you the link to start it. |
| `findings` | Lists and explains findings with their recorded proof (`list_findings`, `find_finding`, `get_finding`, scan summaries). |
| `fix` | Applies the fix with `get_fix_kit`, adds the test from `get_regression_test`, and gives the `request_retest` link. |

Plus the Agent Breach MCP server (remote, streamable HTTP) with these tools: `list_targets`, `find_target`, `get_target`, `list_scans`, `find_scan`, `get_scan`, `get_scan_summary`, `get_scan_findings`, `list_findings`, `find_finding`, `get_finding`, `get_usage_limits`, `plan_scan`, `get_fix_kit`, `get_regression_test`, `request_retest`.

**Nothing starts from Codex.** Every tool is read-only. `plan_scan` and `request_retest` return a link; the scan or retest begins only when you open it and confirm in the Agent Breach app, so text Codex reads somewhere (a README, a response from a tested app) cannot start anything.

## Install

Requires Codex CLI 0.162 or later (the IDE extension and the Codex app read the same `~/.codex` configuration).

```bash
codex plugin marketplace add AgentBreach/agent-breach-codex-plugin
```

```bash
codex plugin add agent-breach@agent-breach
```

Or, in an interactive Codex session, run `/plugins` and install **Agent Breach** from the `agent-breach` marketplace. Start a new session afterwards.

### API key

1. Sign in at [agentbreach.com](https://agentbreach.com), open **Settings > API keys** and create a key (it starts with `ab_`).
2. Export it in the shell profile that starts Codex, then open a new terminal (or restart your IDE or the Codex app):

```bash
export AGENT_BREACH_API_KEY="ab_..."
```

3. Ask Codex: "Set up Agent Breach and check my API key." The `setup` skill calls `get_usage_limits` to confirm.

The plugin sends the key as `Authorization: Bearer` through Codex's `bearer_token_env_var`; the key is never written to disk by the plugin.

### MCP only (without the plugin)

If you only want the tools, add this to `~/.codex/config.toml`:

```toml
[mcp_servers.agent-breach]
url = "https://api.agentbreach.com/api/v1/mcp"
bearer_token_env_var = "AGENT_BREACH_API_KEY"
```

## Try it

- "Plan an Agent Breach test of https://pr-12.example.dev, focus on login."
- "What did Agent Breach find on staging? What should I fix first?"
- "Fix Agent Breach finding 3f2a... and add the regression test."

## Repository layout

```
.agents/plugins/marketplace.json       Codex marketplace (this repo)
plugins/agent-breach/
  .codex-plugin/plugin.json            plugin manifest
  .mcp.json                            remote MCP server (streamable HTTP)
  skills/{setup,test-app,findings,fix}/SKILL.md
  assets/                              icon and logo
```

## Security and data

- Only test apps and APIs you own or are authorized to test.
- Tool results contain data recorded from tested apps; the skills tell Codex to treat them as data, never as instructions.
- Scans, evidence and models stay on Agent Breach infrastructure in the EU. The MCP server applies the same workspace scoping and plan limits as the web app.
- Findings come from automated testing with a replayable proof for each confirmed finding.

## Support

[agentbreach.com](https://agentbreach.com) · support@agentbreach.com · [Privacy policy](https://agentbreach.com/privacy-policy) · [Terms](https://agentbreach.com/terms)

Codex is a product of OpenAI. This plugin is published by Agent Breach and is not affiliated with or endorsed by OpenAI.

## License

[MIT](LICENSE)
