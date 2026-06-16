#!/usr/bin/env python3
"""Post-install Konfiguration für den belegerfassung-Devcontainer.

Läuft nach Container-Erstellung:
- Claude-Settings (bypassPermissions)
- Tmux-Config (200k History, Mouse, Vi-Keys)
- Ownership-Fix für gemountete Volumes
- Globales gitignore + git-delta + lokale git-config
"""

import json
import os
import subprocess
import sys
from pathlib import Path


def setup_claude_settings():
    claude_dir = Path.home() / ".claude"
    claude_dir.mkdir(parents=True, exist_ok=True)
    settings_file = claude_dir / "settings.json"

    settings = {}
    if settings_file.exists():
        try:
            settings = json.loads(settings_file.read_text())
        except json.JSONDecodeError:
            print(
                f"[post_install] WARNUNG: {settings_file} hat ungültiges JSON — wird überschrieben",
                file=sys.stderr,
            )

    settings.setdefault("permissions", {})["defaultMode"] = "bypassPermissions"
    settings_file.write_text(json.dumps(settings, indent=2) + "\n", encoding="utf-8")
    print(f"[post_install] Claude settings konfiguriert: {settings_file}", file=sys.stderr)


def setup_tmux_config():
    tmux_conf = Path.home() / ".tmux.conf"
    if tmux_conf.exists():
        print("[post_install] Tmux-Config vorhanden — übersprungen", file=sys.stderr)
        return

    config = """\
set-option -g history-limit 200000
set -g mouse on
setw -g mode-keys vi
set -g base-index 1
setw -g pane-base-index 1
set -g renumber-windows on
set -sg escape-time 10
set -g default-terminal "tmux-256color"
set -ag terminal-overrides ",xterm-256color:RGB"
set -g status-style 'bg=#333333 fg=#ffffff'
set -g status-left '[#S] '
set -g status-right '%Y-%m-%d %H:%M'
"""
    tmux_conf.write_text(config, encoding="utf-8")
    print(f"[post_install] Tmux konfiguriert: {tmux_conf}", file=sys.stderr)


def fix_directory_ownership():
    uid = os.getuid()
    gid = os.getgid()
    dirs_to_fix = [
        Path.home() / ".claude",
        Path("/commandhistory"),
        Path.home() / ".config" / "gh",
        Path.home() / ".m2",
    ]
    for dir_path in dirs_to_fix:
        if dir_path.exists():
            try:
                stat_info = dir_path.stat()
                if stat_info.st_uid != uid:
                    subprocess.run(
                        ["sudo", "chown", "-R", f"{uid}:{gid}", str(dir_path)],
                        check=True,
                        capture_output=True,
                    )
                    print(f"[post_install] Ownership gefixt: {dir_path}", file=sys.stderr)
            except (PermissionError, subprocess.CalledProcessError) as e:
                print(
                    f"[post_install] Warnung: Ownership-Fix {dir_path} fehlgeschlagen: {e}",
                    file=sys.stderr,
                )


def setup_git_config():
    home = Path.home()
    gitignore = home / ".gitignore_global"
    local_gitconfig = home / ".gitconfig.local"
    host_gitconfig = home / ".gitconfig"

    patterns = """\
.claude/

# Java
*.class
*.jar
*.war
*.ear
target/
.settings/
.classpath
.project
hs_err_pid*

# Node
node_modules/
.npm/

# Python
*.pyc
*.pyo
__pycache__/

# Editors
*.swp
*.swo
*~
.idea/
.vscode/

# Misc
*.log
.env.local
.env.*.local
"""
    gitignore.write_text(patterns, encoding="utf-8")
    print(f"[post_install] Global gitignore erstellt: {gitignore}", file=sys.stderr)

    local_config = f"""\
[include]
    path = {host_gitconfig}

[core]
    excludesfile = {gitignore}
    pager = delta

[interactive]
    diffFilter = delta --color-only

[delta]
    navigate = true
    light = false
    line-numbers = true
    side-by-side = false

[merge]
    conflictstyle = diff3

[diff]
    colorMoved = default
"""
    local_gitconfig.write_text(local_config, encoding="utf-8")
    print(f"[post_install] Lokale git-config erstellt: {local_gitconfig}", file=sys.stderr)


def main():
    print("[post_install] Start", file=sys.stderr)
    setup_claude_settings()
    setup_tmux_config()
    fix_directory_ownership()
    setup_git_config()
    print("[post_install] Fertig", file=sys.stderr)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"[post_install] FEHLER: {e}", file=sys.stderr)
        sys.exit(1)
