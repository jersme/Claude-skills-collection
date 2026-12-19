---
name: tastelab
description: >-
  Settle visual direction, motion and interface copy with the user in their browser before writing production UI code, using the TasteLab MCP server (PostHog/tastelab).
  Use when starting a new page, flow, component, animation or piece of UI copy where the look, feel or wording is still open, when the user asks to see options or compare variants first, or when they mention TasteLab or a taste round.
  Needs the tastelab MCP server; this skill covers setup when it is missing.
---

# TasteLab

TasteLab is a local MCP server with a browser review page. You send it a round of throwaway sketches, copy variants and questions. The user rates them, edits copy, answers and draws, then submits. You get structured feedback back and only then write real code.

Use it when the direction is open. Skip it for a bug fix, a small tweak to an existing screen, or work where the user already gave an exact design.

## Before the first round

Check that the `create_round` and `get_feedback` tools from the `tastelab` MCP server are available. If they are not, go to [Setup](#setup) and tell the user what is missing. Do not fall back to describing options in chat and calling it a round.

## Running a round

Call `create_round` with a title, a goal and 1 to 12 items. Four to six is a good size. The call opens the browser page and waits until the user submits, so tell the user to look at their browser.

Every item needs an `id`, a `kind`, a `title` and a `question` that says what you want judged.

| Kind | Use it for | Payload |
|---|---|---|
| `question` | Getting references, trade-offs or a rough drawing before or beside sketches | `response` with a `kind` of `text`, `single_select`, `multi_select`, `spectrum` or `sketch` |
| `ui` | A static layout or component direction | `html`: one self-contained HTML, CSS and JS document |
| `animation` | How something moves | `html`, as for `ui` |
| `pair` | A direct choice between two options | `pair` with a label and HTML for each side |
| `copy` | Tone and wording | `copy_variants`: two or three variants, each a list of slots |
| `url` | A screen that already runs locally | `url` on `localhost` or `127.0.0.1` only |

For `question` items: `single_select` and `multi_select` take `response.options`, and `spectrum` takes `response.spectrum` with a label for each end of a 1 to 5 scale. A `sketch` response gives the user a canvas and comes back to you as a PNG, so look at the image.

### Writing sketches

* Keep each sketch self-contained. It runs in a sandboxed frame with no access to the project.
* Style with the theme variables so sketches match the project and both colour schemes: `--background`, `--foreground`, `--primary`, `--primary-foreground`, `--border`, `--card`, `--muted`, `--muted-foreground`, `--radius`.
* Put `data-copy-slot="<id>"` on headlines, body text and buttons the user may want to reword. Add `data-copy-label` to name the slot. Edits come back as exact before and after text.
* Sketches are for judging direction. Do not build them in the project's framework or wire them to real data.

### Choosing what to show

On an open brief, show options that differ in structure, not five versions of one layout. Pair one or two `question` items with three or four distinct concepts. Small variations only make sense once a direction has been accepted.

## Reading the result

The result carries an overall `direction` plus, per item, a verdict (`accept`, `maybe`, `reject`), quick tags, notes, answers and copy edits.

* `on_track`: build the accepted direction in the real codebase. Apply every copy edit as written.
* `refine`: keep the accepted structure, fix what the notes and tags call out, and run a shorter round only if the open points are still visual.
* `rethink`, or mostly `reject` and `maybe`: drop the layout. Do not iterate on it. Run a round led by questions (references, what felt wrong, a sketch canvas) or pitch concepts that share nothing with the last set.

If `create_round` is cut off by a client timeout, call `get_feedback` with the `round_id` to pick up the draft or submitted feedback. It does not block.

Treat the feedback as the brief for the implementation. Quote the user's notes back when you explain what you built.

## Setup

The server is a single binary. On macOS and Linux the project ships an installer that downloads a release, checks its SHA-256 and puts `tastelab` in `~/.local/bin`. Ask the user before downloading or registering anything.

```bash
curl -fsSL https://raw.githubusercontent.com/PostHog/tastelab/main/install.sh | TASTELAB_VERSION=v0.1.0 sh
```

```bash
claude mcp add --scope user --transport stdio tastelab -- tastelab mcp
```

The tools appear in the next Claude Code session. The review page runs on `127.0.0.1:4179`, or the next free port.

Optional: `tastelab init` in a repository writes `.tastelab/tastelab.toml`, where the project's colour tokens, CSS files and fonts can be declared so sketches use the real theme.

Full reference: https://github.com/PostHog/tastelab
