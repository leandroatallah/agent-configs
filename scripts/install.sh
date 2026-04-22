#!/bin/bash
set -e

# Bootstrap new consumer project with agent-configs

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "Initializing agent-configs for this project..."

# Step 1: Create directory structure
mkdir -p .agents/{agents,skills,work/{active,backlog,done},hooks}
echo "Created .agents directory structure"

# Step 2: Copy config template
if [[ ! -f agents-config.yaml ]]; then
    cp "$REPO_ROOT/agents-config.example.yaml" agents-config.yaml
    echo "Created agents-config.yaml (edit this to customize)"
else
    echo "agents-config.yaml already exists, skipping"
fi

# Step 3: Render constitution.md.tmpl
echo ""
echo "Configuring constitution.md. Answer the following:"
read -p "Project name (e.g., MyApp): " PROJECT_NAME
read -p "Primary language (e.g., Go, Python, Rust): " LANGUAGE
read -p "Framework/Runtime (e.g., Ebitengine, Django, none): " FRAMEWORK
read -p "Core module path (e.g., internal/core): " CORE_MODULE
read -p "App module path (e.g., internal/app): " APP_MODULE

sed "s|{{PROJECT_NAME}}|$PROJECT_NAME|g; \
     s|{{LANGUAGE}}|$LANGUAGE|g; \
     s|{{FRAMEWORK}}|$FRAMEWORK|g; \
     s|{{CORE_MODULE}}|$CORE_MODULE|g; \
     s|{{APP_MODULE}}|$APP_MODULE|g" \
    "$REPO_ROOT/templates/constitution.md.tmpl" > .agents/constitution.md

echo "Created .agents/constitution.md"

# Step 4: Copy WORKFLOW.md and AGENTS.md
cp "$REPO_ROOT/templates/WORKFLOW.md" .agents/WORKFLOW.md
cp "$REPO_ROOT/templates/AGENTS.md.tmpl" .agents/AGENTS.md
sed -i '' "s|{{PROJECT_NAME}}|$PROJECT_NAME|g" .agents/AGENTS.md
sed -i '' "s|{{LANGUAGE}}|$LANGUAGE|g" .agents/AGENTS.md
sed -i '' "s|{{FRAMEWORK}}|$FRAMEWORK|g" .agents/AGENTS.md
sed -i '' "s|{{CORE_MODULE}}|$CORE_MODULE|g" .agents/AGENTS.md
sed -i '' "s|{{APP_MODULE}}|$APP_MODULE|g" .agents/AGENTS.md
echo "Created .agents/WORKFLOW.md and .agents/AGENTS.md"

# Step 5: Copy hooks README
mkdir -p .agents/hooks
cp "$REPO_ROOT/templates/hooks-README.md" .agents/hooks/README.md
echo "Created .agents/hooks/README.md"

# Step 6: Run first sync
echo ""
echo "Running initial sync..."
bash "$SCRIPT_DIR/sync.sh"

echo ""
echo "✓ Setup complete! Next steps:"
echo "  1. Edit agents-config.yaml to customize included agents/skills"
echo "  2. Edit .agents/constitution.md to define your project's standards"
echo "  3. Check .agents/hooks/README.md for extension point documentation"
echo "  4. Run 'bash scripts/sync.sh' anytime to update from shared repo"
