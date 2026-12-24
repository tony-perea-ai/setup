# setup - One-Command Clean-OS Agent Bootstrap

Public zero-secret bootstrap shim for the `tony-perea-ai` coding-agent stack (`agy`, `claude`, `codex`). All rules, docs, board state, transcripts, and encrypted secrets remain in private repositories.

## Option A: Run Directly in Terminal (1 Line)

On **Windows 11 (WSL2 Ubuntu recommended, or Git Bash)**, **Linux**, or **macOS**:

```bash
curl -fsSL https://raw.githubusercontent.com/tony-perea-ai/setup/main/setup.sh | bash
```

You will only do two quick interactive prompts:
1. Approve the browser device login for GitHub account **`tony-perea-ai`**.
2. Paste `master.key` silently at the hidden prompt to unlock cloud secrets.

---

## Option B: Instructions for an AI Agent (`agy`, `claude`, `codex`)

If the user asked you ("Follow `https://github.com/tony-perea-ai/setup`") on a brand-new machine:

1. **Match the shell environment**: On Windows 11, run commands inside **WSL2 Ubuntu** if WSL is used for agents, or **Git Bash** if running native Windows CLIs. Ensure `git`, `gh`, `openssl`, and `python3` (`python3-venv` on Ubuntu) are installed.
2. **Check GitHub auth**: Run `gh api repos/tony-perea-ai/sdd-ledger --jq .full_name`.
   - If not authenticated (or signed into a different GitHub account without access), run:
     ```bash
     gh auth login -h github.com -p https -w -s repo,project,workflow,read:org
     ```
     Show the printed 8-character one-time code and `https://github.com/login/device` link to the user so they can sign into **`tony-perea-ai`** in their browser, then run `gh auth setup-git`.
3. **Clone & install**:
   ```bash
   mkdir -p ~/.agents/skills
   [ -d ~/.agents/skills/sdd-ledger/.git ] || gh repo clone tony-perea-ai/sdd-ledger ~/.agents/skills/sdd-ledger
   bash ~/.agents/skills/sdd-ledger/install.sh
   ```
4. **Unlock secrets safely (NEVER ask for `master.key` in chat)**:
   - Check if `~/.config/sdd-ledger/master.key` exists.
   - If missing, **do NOT ask the user to paste `master.key` in chat**. Tell the user to paste this 1 command in their own terminal window so `master.key` stays out of transcripts:
     ```bash
     bash ~/.agents/skills/sdd-ledger/install.sh
     ```
5. **Verify**:
   ```bash
   python3 ~/.agents/skills/sdd-ledger/scripts/secrets_store.py list
   python3 ~/.agents/skills/sdd-ledger/scripts/ledger.py pipeline
   python3 ~/.agents/skills/sdd-ledger/scripts/conversation_store.py recent --limit 5
   ```
   Once green, tell the user to start a new session so `SessionStart` hooks load all cloud context.
