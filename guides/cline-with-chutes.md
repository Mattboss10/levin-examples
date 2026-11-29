# Add Levin to Cline, with a Chutes model

Tested 2026-11-29: Cline in VS Code on macOS, Chutes model `google/gemma-4-31B-turbo-TEE`.

Cline is a coding agent for VS Code. [Chutes](https://chutes.ai) (Bittensor subnet 64) serves
open models through an OpenAI-compatible API, and Cline can use it. Levin is an MCP server that
proves code checks, so an agent can ask "is this rule ever broken?" and get a certified answer.
This guide connects the two in about five minutes. It is not an official Chutes or Cline
integration.

## 1. Use a Chutes model in Cline

Cline is a VS Code extension: install VS Code, then search **Cline** in the Extensions view
(Cmd+Shift+X on a Mac, Ctrl+Shift+X elsewhere) and install it. Open the Cline panel from the
left bar, click the gear icon, choose the **OpenAI Compatible** provider and enter:

- **Base URL:** `https://llm.chutes.ai/v1` (from [Chutes' Cline page](https://chutes.ai/agents/cline))
- **API key:** your Chutes key (starts with `cpk_`)
- **Model ID:** a current one from your Chutes dashboard or `https://llm.chutes.ai/v1/models`.
  Chutes' page shows `google/gemma-4-31B-turbo-TEE` as an example; the catalog changes.

## 2. Add Levin as a remote MCP server

Levin needs no sign-in, no key and nothing installed. In the Cline panel, click the **MCP
Servers** icon, open **Remote Servers** and enter:

- **Server Name:** `levin`
- **Server URL:** `https://mcp.commandersolver.com/mcp`
- **Transport Type:** **Streamable HTTP**

Or add this to `cline_mcp_settings.json` (MCP Servers, Configure, Configure MCP Servers). Set
`type` explicitly: Cline's [docs](https://docs.cline.bot/mcp/configuring-mcp-servers) say that
leaving it out selects the older SSE transport.

```json
{
  "mcpServers": {
    "levin": {
      "type": "streamableHttp",
      "url": "https://mcp.commandersolver.com/mcp",
      "disabled": false,
      "autoApprove": []
    }
  }
}
```

## 3. Try it: one real check in about 10 seconds

Ask Cline:

> Call the levin_try tool and tell me what it checked, the answer and the time.

Depending on your Cline auto-approve settings, it may ask you to approve the call first. It
returns a certified answer to a real check (a
billing refactor must give the same totals as the original, for every 7-bit input), the time,
and how many pieces Levin split it into. Every piece's proof is checked by cake_lpr, a proof
checker whose own correctness is mathematically proven.

## 4. Check your own code

If `cbmc --version` (C, C++) or `cargo kani --version` (Rust) works on your machine, ask:

> Use Levin to check that `<function name>` can never <the rule you care about>.

Cline writes the harness, runs your checker for a few seconds, and sends the check to Levin
only if it is slow and only after you agree. **Only the numbered formula leaves your machine:**
no source code, file names or variable names ([privacy](https://mcp.commandersolver.com/privacy)).
No checker yet? CBMC installs with `brew install cbmc`, or see
[the examples](https://github.com/Mattboss10/levin-examples) for a slow check to try.

Free during the demo: up to 30 checks an hour per address.

