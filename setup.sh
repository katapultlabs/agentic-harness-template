#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[+]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[x]${NC} $1"; }
step()  { echo -e "\n${GREEN}==>${NC} $1"; }

# ------------------------------------------------------------------
# 1. Check / install Bun
# ------------------------------------------------------------------
step "Checking dependencies"

if command -v bun &>/dev/null; then
  info "Bun $(bun --version) found"
else
  warn "Bun not found — installing..."
  curl -fsSL https://bun.sh/install | bash
  export PATH="$HOME/.bun/bin:$PATH"
  info "Bun $(bun --version) installed"
fi

if ! command -v git &>/dev/null; then
  error "Git is required but not installed. Please install Git and re-run."
  exit 1
fi
info "Git $(git --version | cut -d' ' -f3) found"

# ------------------------------------------------------------------
# 2. Install dependencies
# ------------------------------------------------------------------
step "Installing dependencies"
bun install
info "Dependencies installed"

# ------------------------------------------------------------------
# 3. Initialize git repo if needed
# ------------------------------------------------------------------
step "Setting up Git"
if [ ! -d ".git" ]; then
  git init
  info "Git repository initialized"
else
  info "Git repository already initialized"
fi

# ------------------------------------------------------------------
# 4. Verify hooks are executable
# ------------------------------------------------------------------
step "Verifying Claude Code hooks"
if [ -d ".claude/hooks" ]; then
  chmod +x .claude/hooks/*.sh 2>/dev/null || true
  info "Hooks directory found with $(find .claude/hooks -name '*.sh' | wc -l | tr -d ' ') bash hooks"
  info "Configuration: .claude/hooks/hooks.config.json"
else
  warn "No .claude/hooks directory found"
fi

# ------------------------------------------------------------------
# 5. Run checks
# ------------------------------------------------------------------
step "Running verification"

echo -n "  Lint & format... "
if bun run ci &>/dev/null; then
  echo -e "${GREEN}pass${NC}"
else
  echo -e "${RED}fail${NC}"
  warn "Run 'bun run lint:fix' to auto-fix issues"
fi

echo -n "  Type check...    "
if bun run typecheck &>/dev/null; then
  echo -e "${GREEN}pass${NC}"
else
  echo -e "${RED}fail${NC}"
fi

echo -n "  Tests...         "
if bun test &>/dev/null; then
  echo -e "${GREEN}pass${NC}"
else
  echo -e "${RED}fail${NC}"
fi

# ------------------------------------------------------------------
# Done
# ------------------------------------------------------------------
step "Setup complete"
echo ""
info "Run 'bun run dev' to start development"
info "Run 'bun test --watch' for test-driven development"
info "Edit '.claude/hooks/hooks.config.json' to customize hook behavior"
echo ""
