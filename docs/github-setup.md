# GitHub setup

The GitHub connector available in this workspace can inspect and edit repository contents, but it does not expose a create-repository action. Create the empty remote repository once, then push this local project.

## Create the remote

On GitHub, create a repository with:

- Owner: `SinaSalimirad`
- Name: `archlinux-dotfile`
- Description: `A learning-first Arch Linux workstation configuration`
- Initialize with: **nothing** (no README, license, or `.gitignore`), because these files already exist locally.
- Visibility: choose Public or Private.

The user's existing `arch-workstation` repository was configured to use SHA-256 Git object format. If the same format is desired here, select SHA-256 for the new repository before the first push, if GitHub offers the option during creation.

## Extract locally

```bash
mkdir -p ~/Projects
unzip ~/Downloads/archlinux-dotfile-bootstrap.zip -d ~/Projects
cd ~/Projects/archlinux-dotfile
```

## Initialize with SHA-256

Only do this after confirming the GitHub remote also uses SHA-256:

```bash
git init --object-format=sha256 --initial-branch=main
git add .
git commit -m "chore: initialize Arch Linux dotfiles"
git remote add origin git@github.com:SinaSalimirad/archlinux-dotfile.git
git push -u origin main
```

If the remote is SHA-1, do not initialize locally as SHA-256. The local and remote object formats must match.

## Verify

```bash
git rev-parse --show-object-format
git remote -v
git status
```
