# Claude Skills Collection

Personal collection of Claude skills gathered from across the internet, installed locally into Claude Code and versioned on GitHub.

## How it works

* Every skill lives in its own folder under `skills/<skill-name>/` with a `SKILL.md` at its root.
* `sources.tsv` records where each skill came from, when it was added, and any notes (tab separated: `name`, `source`, `added`, `notes`).
* `scripts/sync.sh` does three things in one run:
  1. Symlinks every skill into `~/.claude/skills/`, so Claude Code picks it up and edits here flow straight through.
  2. Rebuilds the index below from each `SKILL.md` frontmatter plus `sources.tsv`.
  3. Commits and pushes to `github.com/jersme/Claude-skills-collection` under the `jersme` account.

## Adding a skill

1. Drop the skill folder into `skills/` (folder name equals the skill `name` in its frontmatter).
2. Add a line to `sources.tsv` with the source URL and date.
3. Run `scripts/sync.sh "Add <skill-name>"`.

Skills for the Claude desktop and web app are uploaded separately as a zipped folder via Settings, Capabilities, Skills.

## Index

<!-- INDEX:START -->

**5 skills** in the collection.

| Skill | What it does | Source | Added | Notes |
|---|---|---|---|---|
| [`code-proof`](skills/code-proof/SKILL.md) | Verify code with Lean 4 and search for counterexamples — use this skill for "is this function right?", "find a bug in this function", bug hunts, properties across many functions, and "prove this C code has no undefined behaviour / meets its spec". Breeze encodes a few functions of any language in a Lean while language, records approximations, and proves or refutes an informal spec with native replay required for counterexamples. Flight mechanically translates code into a shared tested Lean semantics and proves human-approved pinned properties. Cert, when proofcert is installed on Linux x86_64, proves safety and postconditions against CompCert Csem for C code. Every result states lane, domain, assumptions, evidence and limits. | [link](https://github.com/facebookresearch/code-proof) | 2026-12-19 | Upstream a985584 (plugin 0.3.0): skills/code-proof copied unmodified, plus the upstream root LICENSE. Apache-2.0; proofcert/compcert-port is LGPL-2.1. Needs python3 3.11+, elan (Lean 4), git and jq; the cert lane runs on Linux x86_64 only. About 25 MB. |
| [`explainer-video`](skills/explainer-video/SKILL.md) | Replicate the visual styles of 100+ iconic YouTube 3D & animation channels including Vox, Kurzgesagt, Fern, 3Blue1Brown, Johnny Harris, LEMMiNO, Branch Education, OverSimplified, TED-Ed, Hoog and MetaBallStudios in pure Three.js and Canvas code at $0 AI generation cost. Choose from 132 deterministic templates across 8 categories, including 32 developer 3D launch styles, CLI demos and Shorts. Use for youtube-animation, 3d-explainer videos, faceless documentaries, motion graphics, maps, SaaS product launches and open-source project reels. Render 1080p MP4 in 16:9 or 9:16 with neural TTS, captions, Foley, -14 LUFS mastering and automated dual-aspect readcheck QA. | [link](https://github.com/doorlessai/explainer-video) | 2026-12-19 | Upstream 47369c4. Engine bootstraps to ~/.cache/doorlessai on first use (git clone + npm install; needs Node, Chromium, FFmpeg). Modified locally 2026-12-19: removed the affiliate promo instructions (Renoise AI, OpenSpeaker) from SKILL.md and references/audio-tts-guide.md. |
| [`icon-design`](skills/icon-design/SKILL.md) | Work with existing icon systems or create and deliver a custom family. Use for requests like “add a custom icon matching Lucide,” “fix misaligned toolbar icons,” “audit inconsistent SVGs,” “pick a better icon for sharing,” or “trace this screenshot or logo into SVG.” | [link](https://github.com/Jaksenc/icon-design) | 2026-12-19 | Upstream da41f91 (v0.2.0): skills/icon-design copied unmodified, plus the upstream LICENSE (MIT). Self-contained: scripts/icon_tool.py uses only the Python standard library. |
| [`ontology-anything`](skills/ontology-anything/SKILL.md) | Turn a document, table, image, audio clip or video into a verified ontology (typed entities and relations, each with provenance) using the `ontology-anything` CLI. Use when the user wants a knowledge graph, entities and relations, structured facts, or agent memory built from a file. | [link](https://github.com/gogoymh/ontology-anything) | 2026-12-19 | Upstream 7f6eedc (plugin 0.1.0): SKILL.md plus the upstream LICENSE (Apache-2.0). Modified locally 2026-12-19: the install command in Setup now names the ontology-anything package, because the upstream command fails with two packages in the repo. Needs the ontology-anything CLI, built with cargo install --git. Model-based extraction sends file content to OpenRouter unless --offline or a local model server is used. |
| [`tastelab`](skills/tastelab/SKILL.md) | Settle visual direction, motion and interface copy with the user in their browser before writing production UI code, using the TasteLab MCP server (PostHog/tastelab). Use when starting a new page, flow, component, animation or piece of UI copy where the look, feel or wording is still open, when the user asks to see options or compare variants first, or when they mention TasteLab or a taste round. Needs the tastelab MCP server; this skill covers setup when it is missing. | [link](https://github.com/PostHog/tastelab) | 2026-12-19 | Wrapper skill written locally: upstream (5f9d308) is an MCP server with no SKILL.md. Needs the tastelab binary (v0.1.0, ~/.local/bin) registered in Claude Code as MCP server tastelab. |

<!-- INDEX:END -->
