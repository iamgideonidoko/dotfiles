# Codex

Setup links the Rose Pine syntax theme into `~/.codex/themes`. Select it with
`/theme`, or set this in `~/.codex/config.toml`:

```toml
[tui]
theme = "rose-pine"
```

The custom theme colors code blocks and diffs, not the full interface. Select it
with `/theme` in an existing session, or restart Codex after changing the config.
Terminal colors come from Ghostty's Rose Pine theme. Agent directives are generated
from `AGENTS.md` with `make agent-config`.

## Everyday use

Run `make agent-optimize` after installing RTK and the skills. It backs up changed
user configuration, comments out unused MCP registrations, installs RTK's Codex
hook, and copies the optional profiles. Existing authentication, project trust,
permission hooks, browser tools, and document plugins are preserved.

Global Vibe Annotations and Playwright MCP settings are tracked in
`mcp.config.toml`. Run `make agent-optimize` to apply them to
`~/.codex/config.toml` for all Codex aliases. The updater replaces these two
server registrations, preserves unrelated settings, and backs up changes.
Playwright uses the installed Chrome extension; Vibe Annotations requires its
local server on port 3846. Restart Codex sessions after applying changes.

| Command | Shortcut | Purpose |
| --- | --- | --- |
| `codex` | `cx` | Direct Codex using the existing everyday model |
| `codex-economy` | `cxe` | Economy: Luna for focused tasks |
| `codex-deep` | `cxd` | Deep: Astra for difficult tasks |
| `codex-work` | `cxw` | Everyday model with Notion, Atlassian, Jam, Slack, and Figma |
| `codex-headroom` | `cxh` | Optional lossless Headroom proxy; no retrieval MCP |

These aliases take normal Codex arguments. Restart the shell or source `.zshrc`
after changing aliases. Restart Codex sessions to refresh instructions and MCPs.
AoE's new-session agent picker uses `codex-economy`, `codex-deep`, `codex-work`,
and `codex-headroom`. Select `codex` for the everyday mode. The custom entries use full
commands rather than relying on shell alias expansion. They target terminal
sessions; inherited ACP adapters do not execute the wrapper command.
Profiles are separate `~/.codex/<name>.config.toml` files. Academic MCP blocks
remain commented in the base config for manual restoration. Global instructions
load Caveman and Ponytail (full) at the start of every session. Each skill can be
disabled for the session as described in its instructions. Caveman applies to
chat; documents and code retain normal prose. Standard speed remains the default;
stronger models are opt-in.

Design skills load by task: creative interface projects use Taste
(`design-taste-frontend`) first, then Impeccable for critique and refinement.
Product interfaces prioritize Impeccable, with Taste applied selectively.
Canvas Design handles static graphics.
Taste includes a substantial reference library, an asset kit, and browser gates;
it is not an extra pass on every UI edit. Its scripts need Node 22+ and Chrome,
Edge, or Chromium; ffmpeg is optional. The project brief and design system take
precedence over skill defaults. Reuse shared context and checks to avoid duplicate
work. Restore these skills with `make skills-install`.

`make agent-test` checks the configuration transformation without changing user
files. `make agent-verify` checks the applied configuration and exercises RTK's rewrite hook. Headroom
is optional: `make headroom-update` installs the pinned release, and
`make headroom-verify` checks a running local proxy for record preservation, frozen
prefix stability, and absence of retrieval markers without spending model allowance.
This does not validate subscription authentication or provider traffic.
The optional wrapper uses port 8788 to avoid reusing an older persistent proxy on
8787 or interrupting sessions that still use it. It uses documented lossless
compression without Kompress ML startup, model downloads, or a retrieval MCP.
Dense prose passes through. Read lifecycle offloading is disabled.
The wrapper explicitly keeps Serena: Headroom owns the existing registration, and
its `--code-memory none` option would otherwise remove that global registration.
An already-running proxy must be restarted separately to use an
upgraded package; avoid interrupting other active sessions.

## Measure allowance, not compression percentages

For comparable tasks, keep model, reasoning, speed, and starting context fixed.
Record `/status` before and after each task, completed behavior, corrective turns,
elapsed time, and input/cached/output tokens. Alternate direct and Headroom runs
without concurrent sessions or allowance resets. Check several tasks; percentage
rounding makes single tiny tasks unreliable. Keep Headroom only if completed work
uses less allowance without sacrificing correctness or UX.
`make agent-usage` summarizes recent local token counts and recorded allowance
snapshots without printing conversation contents. Those snapshots are account-wide;
they cannot establish per-session savings when other sessions are running.

Use one chat per coherent outcome, resume for related work, and allow native
compaction for long tasks. Prefer targeted searches and focused validation. Do not
remove necessary checks or repeatedly reset useful context to chase token counts.

RTK's native hook covers Codex's `Bash` hook surface. Some desktop/code-mode bridges
can bypass that surface; explicit `rtk` prefixes remain the fallback for supported
commands. The rewrite smoke test validates the processor, not every host's bridge.

References: [RTK Codex hooks](https://github.com/rtk-ai/rtk/blob/develop/hooks/codex/README.md),
[Headroom proxy modes](https://github.com/headroomlabs-ai/headroom/blob/main/docs/content/docs/proxy.mdx),
and [Codex profiles](https://learn.chatgpt.com/docs/config-file/config-advanced).
