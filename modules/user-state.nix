{ ... }:

# Per-user state directories that tools expect to exist with eugene's ownership.
# tmpfiles `d` creates them, and re-applies mode and owner on every boot/switch,
# so a stray `sudo mkdir` can't leave them root-owned.
{
  systemd.tmpfiles.rules = [
    # workspace-mcp (the `google` Gmail/Calendar MCP server for Claude Code):
    # holds client_secret.json and the OAuth tokens, so private to eugene.
    "d /home/eugene/.config/workspace-mcp 0700 eugene users -"
    "d /home/eugene/.config/workspace-mcp/credentials 0700 eugene users -"
  ];
}
