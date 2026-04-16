# Agentic Harness Template

A GitHub template for TypeScript projects that ships with an opinionated harness for AI-assisted development. It includes pre-configured Claude Code hooks that enforce engineering standards, catch mistakes before they happen, and keep your codebase consistent — whether you're coding manually or with an AI agent.

The only runtime dependency for hooks is `bash` and `python3` (both available by default on macOS and Linux).

## What's included

### Toolchain

- **Bun** — runtime, package manager, bundler, and test runner
- **TypeScript 6** — strict mode, bundler module resolution, `noEmit`
- **Biome** — linter and formatter with recommended rules
- **Husky + lint-staged** — pre-commit hooks running Biome on staged files
- **GitHub Actions CI** — runs lint, typecheck, and tests on push/PR to `main`

### Claude Code hooks

All hooks are standalone bash scripts that use `python3` for JSON parsing and regex matching. No framework, no `node_modules` inside `.claude/hooks/` — just scripts that read JSON from stdin and write JSON to stdout.

| Hook | Event | Matcher | What it does |
| --- | --- | --- | --- |
| `dangerous-commands.sh` | PreToolUse | `Bash` | Blocks destructive commands (`rm -rf /`, `git push --force main`, `DROP TABLE`, etc.) |
| `sensitive-files.sh` | PreToolUse | `Edit\|Write` | Prevents modification of `.env`, `.git/`, lock files, private keys |
| `enforce-package-manager.sh` | PreToolUse | `Bash` | Blocks `npm`/`yarn`/`pnpm` commands, suggests `bun` equivalents |
| `conventional-commits.sh` | PreToolUse | `Bash` | Validates commit messages follow conventional format (`feat:`, `fix:`, etc.) |
| `branch-naming.sh` | PreToolUse | `Bash` | Validates branch names follow `type/description` convention |
| `pr-test-gate.sh` | PreToolUse | `Bash` | Runs tests and typecheck before allowing `gh pr create` |
| `biome-format.sh` | PostToolUse | `Write\|Edit` | Auto-formats files after Claude writes/edits them |
| `biome-lint.sh` | PostToolUse | `Write\|Edit` | Reports lint violations back to Claude so it can fix them |

## Getting started

### Prerequisites

- **Bun** (v1.1+) — [bun.sh](https://bun.sh)
- **Git**
- **Claude Code** (optional, for hooks) — [claude.ai/code](https://claude.ai/code)

### Setup

Clone the template and run the setup script:

```bash
git clone <your-repo-url>
cd <your-repo>
bash setup.sh
```

The setup script will:

1. Check for required dependencies (Bun, Git)
2. Install Bun if missing
3. Install project dependencies
4. Initialize Git hooks (Husky)
5. Verify everything works (lint, typecheck, tests)

Or do it manually:

```bash
bun install
bun test
bun run typecheck
bun run ci
```

### Scripts

```bash
bun run dev           # Run src/index.ts in watch mode
bun run build         # Bundle for production
bun run start         # Run production bundle
bun test              # Run tests
bun test --watch      # Run tests in watch mode
bun run typecheck     # Type check with tsc
bun run lint          # Check lint + format
bun run lint:fix      # Fix lint + format issues
bun run ci            # CI check (no auto-fix, fails on violations)
```

## Configuring hooks

All hooks are configured through a single file: `.claude/hooks/hooks.config.json`. Each section has an `enabled` flag — set it to `false` to disable any hook.

### Dangerous commands

Blocks shell commands matching regex patterns. Add or remove patterns to fit your needs.

```jsonc
{
  "dangerousCommands": {
    "enabled": true,
    "blockedPatterns": [
      "rm\\s+-rf\\s+/",
      "git\\s+push\\s+.*--force.*\\s+(main|master)",
      "DROP\\s+TABLE"
      // Add your own patterns here
    ]
  }
}
```

### Sensitive files

Blocks edits to files matching regex patterns against the file path.

```jsonc
{
  "sensitiveFiles": {
    "enabled": true,
    "protectedPatterns": [
      "^\\.env$",
      "^\\.env\\.",
      "\\.git/",
      "\\.pem$",
      "\\.key$"
      // Add your own patterns here
    ]
  }
}
```

### Package manager enforcement

Set `allowed` to your team's package manager. The `alternatives` map defines which commands to block and what to suggest instead.

```jsonc
{
  "enforcePackageManager": {
    "enabled": true,
    "allowed": "bun",
    "alternatives": {
      "npm": {
        "commands": ["npm install", "npm ci", "npm run", "npm exec"],
        "replacements": {
          "npm install": "bun install",
          "npm run": "bun run"
        }
      }
    }
  }
}
```

### Conventional commits

Configure allowed prefixes or supply your own regex pattern. Set `ticketPattern` if your team requires ticket references.

```jsonc
{
  "conventionalCommits": {
    "enabled": true,
    "prefixes": ["feat", "fix", "chore", "docs", "refactor", "test", "ci"],
    "pattern": "^(feat|fix|chore|docs|refactor|test|ci)(\\(.+\\))?!?:\\s.+",
    "requireScope": false,
    "ticketPattern": null
  }
}
```

**Examples of custom patterns:**

```jsonc
// Ticket-first format: PROJ-123: description
{
  "pattern": "^[A-Z]+-\\d+:\\s.+",
  "ticketPattern": "^[A-Z]+-\\d+"
}

// Team-specific prefixes
{
  "prefixes": ["feature", "bugfix", "hotfix", "release"],
  "pattern": "^(feature|bugfix|hotfix|release)(\\(.+\\))?:\\s.+"
}
```

### Branch naming

Configure the regex pattern and provide examples for error messages.

```jsonc
{
  "branchNaming": {
    "enabled": true,
    "pattern": "^(feat|fix|chore|hotfix|release)/[a-z0-9][a-z0-9-]+$",
    "examples": ["feat/add-login", "fix/header-bug", "chore/update-deps"]
  }
}
```

### PR test gate

Configure which commands run before PR creation is allowed.

```jsonc
{
  "prTestGate": {
    "enabled": true,
    "testCommand": "bun test",
    "typecheckCommand": "bun run typecheck",
    "timeout": 60000
  }
}
```

### Biome lint

Configure which file extensions trigger auto-format and lint reporting.

```jsonc
{
  "biomeLint": {
    "enabled": true,
    "extensions": [".ts", ".tsx", ".js", ".jsx", ".json", ".jsonc", ".css"]
  }
}
```

## Project structure

```txt
.
├── .claude/
│   ├── hooks/                    # Claude Code hooks (bash + python3)
│   │   ├── hooks.config.json     # Unified hook configuration
│   │   ├── dangerous-commands.sh
│   │   ├── sensitive-files.sh
│   │   ├── enforce-package-manager.sh
│   │   ├── conventional-commits.sh
│   │   ├── branch-naming.sh
│   │   ├── pr-test-gate.sh
│   │   ├── biome-format.sh
│   │   └── biome-lint.sh
│   └── settings.json             # Hook registrations
├── .github/workflows/ci.yml      # CI pipeline
├── .husky/pre-commit             # Git pre-commit hook
├── src/                          # Source code
├── tests/                        # Tests
├── biome.json                    # Biome config
├── tsconfig.json                 # TypeScript config
├── setup.sh                      # Bootstrap script
└── package.json
```

## License

MIT
