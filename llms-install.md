# Installing Levin's MCP server (for AI agents such as Cline)

Levin is a **remote** MCP server. There is nothing to clone, build or install, and no API key.

Add this entry under `mcpServers` in Cline's MCP settings file, `cline_mcp_settings.json`,
keeping any servers already there. You may edit the file directly; in VS Code it is usually at:

- Windows: `%APPDATA%\Code\User\globalStorage\saoudrizwan.claude-dev\settings\cline_mcp_settings.json`
- macOS: `~/Library/Application Support/Code/User/globalStorage/saoudrizwan.claude-dev/settings/cline_mcp_settings.json`
- Linux: `~/.config/Code/User/globalStorage/saoudrizwan.claude-dev/settings/cline_mcp_settings.json`

If it is elsewhere, the user can open it from Cline: MCP Servers, Configure, Configure MCP
Servers. Set `type` to `streamableHttp` explicitly; without it Cline uses the older SSE
transport.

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

Then check it works: the server lists three tools, `levin_try`, `levin_setup` and `levin_job`.
Call `levin_try` (no input): it runs a real built-in check and returns "no bug, certified" in
about 10 seconds.

For the user's own code, call `levin_setup` with `checker` set to `cbmc` (C, C++) or `kani`
(Rust) and follow its steps. They need CBMC or Kani installed locally, and nothing is sent to
Levin until the user agrees. Only the numbered SAT formula leaves the machine: no source code,
file names or variable names. Privacy: https://mcp.commandersolver.com/privacy
