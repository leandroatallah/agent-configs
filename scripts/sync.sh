#!/bin/bash
set -e

# Sync script for agent-configs: pull shared agents/skills, merge with local overrides, generate tool-specific outputs

# Find project root (where agents-config.yaml is)
PROJECT_ROOT="${PROJECT_ROOT:-.}"
if [[ ! -f "$PROJECT_ROOT/agents-config.yaml" ]]; then
    echo "Error: agents-config.yaml not found in $PROJECT_ROOT"
    exit 1
fi

CONFIG_FILE="$PROJECT_ROOT/agents-config.yaml"

# Parse YAML config (simple grep-based approach)
SHARED_REPO=$(grep "^shared_repo:" "$CONFIG_FILE" | awk -F'"' '{print $2}')
SHARED_REF=$(grep "^shared_ref:" "$CONFIG_FILE" | awk -F'"' '{print $2}')
CACHE_DIR=$(grep "^cache_dir:" "$CONFIG_FILE" | awk -F'"' '{print $2}' | sed "s|~|$HOME|")

echo "Syncing agents/skills..."
echo "  Shared repo: $SHARED_REPO"
echo "  Ref: $SHARED_REF"
echo "  Cache: $CACHE_DIR"

# Step 1: Fetch or update shared repo in cache
if [[ -d "$CACHE_DIR/.git" ]]; then
    echo "Updating cached repo..."
    (cd "$CACHE_DIR" && git fetch origin && git checkout "$SHARED_REF")
else
    echo "Cloning shared repo to cache..."
    mkdir -p "$CACHE_DIR"
    git clone "$SHARED_REPO" "$CACHE_DIR"
    (cd "$CACHE_DIR" && git checkout "$SHARED_REF")
fi

# Step 2: Create temp staging directory
STAGE_DIR=$(mktemp -d)
trap "rm -rf $STAGE_DIR" EXIT

mkdir -p "$STAGE_DIR/agents" "$STAGE_DIR/skills"

# Helper: copy agents (include_agents filter)
copy_agents() {
    if grep -q "^include_agents:" "$CONFIG_FILE"; then
        # Copy only specified agents
        while IFS= read -r agent; do
            [[ -z "$agent" || "$agent" == "include_agents:" ]] && continue
            agent_name=$(echo "$agent" | sed 's/^[[:space:]]*-[[:space:]]*//; s/[[:space:]]*$//')
            if [[ -f "$CACHE_DIR/agents/${agent_name}.md" ]]; then
                cp "$CACHE_DIR/agents/${agent_name}.md" "$STAGE_DIR/agents/"
            fi
        done < <(sed -n '/^include_agents:/,/^[a-z]/p' "$CONFIG_FILE" | head -n -1)
    else
        # Copy all agents from shared repo
        cp -r "$CACHE_DIR/agents"/*.md "$STAGE_DIR/agents/" 2>/dev/null || true
    fi
}

# Helper: copy skills (include_skills filter)
copy_skills() {
    if grep -q "^include_skills:" "$CONFIG_FILE"; then
        # Copy only specified skills
        while IFS= read -r skill; do
            [[ -z "$skill" || "$skill" == "include_skills:" ]] && continue
            skill_name=$(echo "$skill" | sed 's/^[[:space:]]*-[[:space:]]*//; s/[[:space:]]*$//')
            if [[ -d "$CACHE_DIR/skills/${skill_name}" ]]; then
                cp -r "$CACHE_DIR/skills/${skill_name}" "$STAGE_DIR/skills/"
            fi
        done < <(sed -n '/^include_skills:/,/^[a-z]/p' "$CONFIG_FILE" | head -n -1)
    else
        # Copy all skills from shared repo
        cp -r "$CACHE_DIR/skills"/* "$STAGE_DIR/skills/" 2>/dev/null || true
    fi
}

echo "Staging shared agents and skills..."
copy_agents
copy_skills

# Step 3: Overlay local overrides
if [[ -d "$PROJECT_ROOT/.agents/agents" ]]; then
    echo "Overlaying local agent overrides..."
    cp -r "$PROJECT_ROOT/.agents/agents"/* "$STAGE_DIR/agents/" 2>/dev/null || true
fi

if [[ -d "$PROJECT_ROOT/.agents/skills" ]]; then
    echo "Overlaying local skill overrides..."
    cp -r "$PROJECT_ROOT/.agents/skills"/* "$STAGE_DIR/skills/" 2>/dev/null || true
fi

# Step 4: Determine which targets to generate
TARGETS_CLAUDE=$(grep "^targets:" -A 10 "$CONFIG_FILE" | grep "claude:" | awk '{print $2}' | tr '[:upper:]' '[:lower:]')
TARGETS_KIRO=$(grep "^targets:" -A 10 "$CONFIG_FILE" | grep "kiro:" | awk '{print $2}' | tr '[:upper:]' '[:lower:]')
TARGETS_QWEN=$(grep "^targets:" -A 10 "$CONFIG_FILE" | grep "qwen:" | awk '{print $2}' | tr '[:upper:]' '[:lower:]')
TARGETS_GEMINI=$(grep "^targets:" -A 10 "$CONFIG_FILE" | grep "gemini:" | awk '{print $2}' | tr '[:upper:]' '[:lower:]')

# Default to claude=true if not specified
TARGETS_CLAUDE=${TARGETS_CLAUDE:-true}

# Step 5: Run sync scripts
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "$TARGETS_CLAUDE" == "true" ]] || [[ "$TARGETS_KIRO" == "true" ]] || [[ "$TARGETS_QWEN" == "true" ]] || [[ "$TARGETS_GEMINI" == "true" ]]; then
    echo "Running agent sync..."
    bash "$SCRIPT_DIR/lib/sync-agents.sh" "$STAGE_DIR/agents" "$PROJECT_ROOT/.claude"
fi

echo "Running skills sync..."
bash "$SCRIPT_DIR/lib/sync-skills.sh" "$STAGE_DIR/skills" "$PROJECT_ROOT"

echo "✓ Sync complete"
