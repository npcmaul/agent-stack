---
name: mcp-builder
description: "Design lean, high-accuracy Model Context Protocol (MCP) servers inspired by anthropics/skills mcp-builder and tool-reduction benchmarks: <=25 active tools, compact schemas, deferred loading, deterministic error contracts, and zero secret mounting into containers."
---

# Lean MCP Server Architecture (`mcp-builder`)

Curated from `anthropics/skills` (`mcp-builder`) and MCP tool-bloat benchmarks (`> 30-50` eager tools sharply degrade selection accuracy and burn `30k-60k` Turn-1 tokens).

## 1. Tool-Reduction & Budget Rules (Hard Limits)

- **Hard Tool Cap:** Keep each MCP server focused (`<= 12` tools per server; **`<= 25` total eager MCP tools** across an active agent profile). Prefer 1 well-parameterized CLI/query tool over 20 fragmented CRUD wrappers.
- **CLI Over MCP When Stateless:** If a capability is stateless and terminal-native (e.g., `git`, `gh`, `agent-browser`, `ruff`, `duckdb`), expose a lean CLI + compact skill (`0` Turn-1 schema tokens!) instead of an MCP server.
- **Compact Descriptions & Strict Schemas:** Keep parameter descriptions crisp (`<= 1` sentence each), enforce typed enums/ranges, and return bounded, filtered JSON payloads (never dump 50 KB raw blobs into LLM context).

## 2. Four-Phase Build Loop

1. **Contract Research:** Audit real caller workflows first; design the minimal set of high-leverage `Tools` and `Resources` with deterministic pagination/limits and actionable error messages (`Error: ... Actionable fix: ...`).
2. **Implementation (`FastMCP` Python or official TypeScript SDK):** Use stdio transport for local servers; validate all path/URI arguments against explicit allowlists to prevent path traversal; never log secrets to stdout/stderr.
3. **Host-Side Security Boundary:** For Dockerized agents (Hermes `v1.0.2+`), run companion MCP servers on the host process over guarded stdio - never mount host credentials, `.env`, or raw DB files into the container.
4. **Live Verification & Eval:** Test every tool end-to-end (happy path, invalid input, missing resource, permission boundary) and measure exact JSON schema byte/token footprint (`total_bytes / 4`).
