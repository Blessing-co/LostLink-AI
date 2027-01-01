# Create issues automatically from WSL

## 1. Install and log in (once)
```bash
sudo apt update && sudo apt install -y gh git unzip
gh auth login   # GitHub.com > HTTPS > web browser
```

## 2. Add the kit to your clone
```bash
git clone https://github.com/Tech4Aditya/LostLink-AI.git
cd LostLink-AI
unzip /mnt/c/Users/<WindowsUser>/Downloads/lostlink-kit.zip -d .
```

## 3. Preview, then create
```bash
bash scripts/setup-issues.sh --dry-run
bash scripts/setup-issues.sh
```
Re-running skips issues whose title already exists.

## 4. Commit
```bash
git add CONTRIBUTING.md CODE_OF_CONDUCT.md SECURITY.md .github docs/ISSUES_WSL.md scripts/setup-issues.sh
git commit -m "docs: add community files and issue setup script"
git push
```

## One issue by hand
```bash
gh issue create --title "Title" --body "Details" --label bug
```

## Errors
| Error | Fix |
|---|---|
| `$'\r': command not found` | `sed -i 's/\r$//' scripts/setup-issues.sh` |
| `gh: command not found` | Repeat step 1 |
| `Resource not accessible` or 403 | `gh auth login` with the repo owner's account |
| Issues are disabled | Settings > General > Features > Issues |
