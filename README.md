# agent-configs

Shared repository for reusable AI agents, skills, and workflow templates. Extract agent and skill definitions from your projects and sync them across your entire workspace without duplication.

## Features

- **Reusable agents and skills** — Define once, use everywhere
- **Tool-agnostic** — Automatically syncs to Claude, Kiro, Qwen, Gemini formats
- **Override-friendly** — Local definitions shadow shared ones; no conflicts
- **Modular** — Cherry-pick which agents and skills you need per project
- **Cacheable** — Shared repo is fetched once and cached locally

## Installation

### New Project

```bash
curl -sSL https://raw.githubusercontent.com/leandroatallah/agent-configs/main/scripts/install.sh | bash
```

This bootstraps a new project with:
- `.agents/` directory structure
- `agents-config.yaml` template
- `.agents/constitution.md` (customized for your project)
- `.agents/WORKFLOW.md` (SDD pipeline docs)
- `.agents/AGENTS.md` (testing and coverage guidelines)
- First sync complete

### Existing Project

1. Copy `agents-config.example.yaml` to your project root as `agents-config.yaml`
2. Edit it to pinpoint your shared repo and desired agents/skills
3. Run `bash scripts/sync.sh` (or create a symlink to this repo's sync.sh)

## Configuration

Edit `agents-config.yaml` in your project root:

```yaml
shared_repo: "https://github.com/leandroatallah/agent-configs"
shared_ref: "main"                    # branch, tag, or commit SHA
cache_dir: "~/.cache/agent-configs"   # Where to cache the shared repo

# Cherry-pick agents (omit to include all)
include_agents:
  - spec-engineer
  - feature-implementer
  - tdd-tester

# Cherry-pick skills (omit to include all)
include_skills:
  - caveman
  - adr-writer
  - agent-workflow

# Which platforms to generate for
targets:
  claude: true    # .claude/agents/ and .claude/skills/
  kiro: false     # .kiro/agents/ and .kiro/skills/
  qwen: false
  gemini: false
```

### Updating `shared_ref`

To update to a new version of the shared repo:

1. Edit `agents-config.yaml` and change `shared_ref` (branch, tag, or commit SHA)
2. Run `bash scripts/sync.sh`

This allows deliberate, pinned upgrades without automatic updates.

## Syncing

### Manual Sync

```bash
bash scripts/sync.sh
```

Syncing:
1. Clones/updates the shared repo to the cache directory
2. Filters agents and skills based on `include_agents` and `include_skills`
3. Overlays local `.agents/` files (local files shadow shared ones)
4. Generates tool-specific outputs (Claude, Kiro, Qwen, Gemini)

### Sync Output

- `.claude/agents/` — Claude Code agents
- `.claude/skills/` — Claude Code skills
- `.kiro/agents/`, `.qwen/agents/`, `.gemini/agents/` — (if enabled in targets)

**Do not edit these directories directly.** They are regenerated on each sync.

## Overriding Shared Definitions

To override a shared agent or skill, create a local file with the same name in `.agents/`:

```bash
# Override spec-engineer agent
.agents/agents/spec-engineer.md

# Override go-testing skill
.agents/skills/go-testing/SKILL.md
```

Local files take precedence. On the next sync, your local definitions are included in the generated output.

**Conflict resolution:** Last-one-wins. If both `.agents/agents/spec-engineer.md` and the shared repo have `spec-engineer.md`, the local version is used.

## Directory Structure

```
agent-configs/
├── agents/                        # agent definitions
│   ├── spec-engineer.md
│   ├── feature-implementer.md
│   └── ...
├── skills/                        # skill definitions (folder-based)
│   ├── adr-writer/SKILL.md
│   ├── caveman/SKILL.md
│   └── ...
├── templates/
│   ├── constitution.md.tmpl       # Templated project constitution
│   ├── AGENTS.md.tmpl             # Templated testing guidelines
│   ├── WORKFLOW.md                # SDD pipeline (copy-as-is)
│   └── hooks-README.md            # Extension hook documentation
├── scripts/
│   ├── sync.sh                    # Main orchestrator (consumer projects use this)
│   ├── install.sh                 # Bootstrap new projects
│   └── lib/
│       ├── sync-agents.sh         # Generate agent tool outputs
│       └── sync-skills.sh         # Generate skill tool outputs
├── agents-config.example.yaml     # Example config (copy to consumer projects)
├── README.md                      # This file
└── LICENSE                        # MIT
```

## Extending the Shared Repo

To add a new agent or skill to the shared repo:

1. Create `agents/my-agent.md` or `skills/my-skill/SKILL.md` in this repo
2. Follow the frontmatter format (see existing agents/skills for examples)
3. Test locally: create `agents-config.yaml` in a test project, add `my-agent` to `include_agents`, run sync
4. Commit and push
5. Consumers update their `shared_ref` to pick up the change

## Publishing New Versions

Tag releases using semantic versioning:

```bash
git tag -a v1.0.0 -m "First stable release"
git push origin v1.0.0
```

Consumers can then pin to `v1.0.0` in their `agents-config.yaml`:

```yaml
shared_ref: "v1.0.0"
```

## Troubleshooting

### Cache issues

Clear the cache and re-sync:

```bash
rm -rf ~/.cache/agent-configs
bash scripts/sync.sh
```

### Missing agents or skills after sync

Check `agents-config.yaml`:
- Verify `include_agents` and `include_skills` list the names correctly
- If omitted, all agents and skills are included by default
- Confirm `shared_ref` points to a valid branch/tag/commit

### Local override not appearing in output

Ensure local files are in the correct location:
- Agents: `.agents/agents/my-agent.md`
- Skills: `.agents/skills/my-skill/SKILL.md`

Run sync again. Local files are merged *after* shared definitions, so they always win.

## Contributing

This repo is managed by [@leandroatallah](https://github.com/leandroatallah). Pull requests welcome!

## License

MIT. See LICENSE file.
