# ==============================================================================
#                  CACHYOS / HYPRLAND - FISH CONFIGURATION
#                     Config file: ~/.config/fish/config.fish
# ==============================================================================

# 1. LOAD DEFAULT CACHYOS CONFIG & SYSTEM PATH
if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# User binary directories & default paths
fish_add_path ~/.local/bin
fish_add_path ~/.cargo/bin
if not set -q MAKEPRJ_FORM_PATH
    set -g MAKEPRJ_FORM_PATH "$HOME/Workspace/Projects/CPP/form.txt"
end

# ------------------------------------------------------------------------------
# 2. TERMINAL WELCOME MESSAGE (GREETING)
# ------------------------------------------------------------------------------
# By default, CachyOS runs fastfetch when opening a terminal.
# To disable the greeting message / fastfetch, uncomment the line below:
# set -g fish_greeting ""

# Or customize fastfetch execution:
function fish_greeting
    fastfetch
end


# ==============================================================================
# 3. COMMAND SHORTCUTS USING ABBREVIATIONS (`abbr` - RECOMMENDED IN FISH)
# ==============================================================================
# Tip: Unlike `alias`, when you type a shortcut (e.g. `gs`) and press Space or Enter,
# Fish automatically expands it to the full command (`git status`).
# This keeps your history clean and lets you inspect flags before execution.

if status is-interactive
    starship init fish | source

    # --- [A] DIRECTORY NAVIGATION & FILE LISTING (Using modern eza) ---
    abbr -a l   'eza -lh --icons --group-directories-first'      # Detailed list with icons
    abbr -a la  'eza -lah --icons --group-directories-first'     # List all including hidden files
    abbr -a lt  'eza --tree --level=2 --icons'                   # Tree view 2 levels deep
    abbr -a ..  'cd ..'
    abbr -a ... 'cd ../..'
    abbr -a .... 'cd ../../..'

    # --- [B] PACKAGE & SYSTEM MANAGEMENT (Pacman & Yay on Arch/CachyOS) ---
    abbr -a p   'sudo pacman -S --needed'       # Install official packages
    abbr -a pu  'sudo pacman -Syu'     # Update entire system
    abbr -a pr  'sudo pacman -Rns'     # Remove package with dependencies and unneeded files
    abbr -a ps  'pacman -Ss'           # Search package in official repos
    abbr -a y   'yay -S --needed'               # Install package from AUR / Pacman
    abbr -a yu  'yay -Syu'             # Update system + AUR packages
    abbr -a ys  'yay -Ss'              # Search package on AUR

    # --- [C] EDITORS & UTILITIES ---
    abbr -a v   'nvim'                 # Open Neovim quickly
    abbr -a nv  'nvim'
    abbr -a c   'clear && fastfetch'                # Clear terminal screen
    abbr -a cat 'bat --paging=never'   # Syntax-highlighted cat with bat
    abbr -a f   'fastfetch'            # Run fastfetch again

    # --- [D] GIT SHORTCUTS ---
    abbr -a g   'git'
    abbr -a gs  'git status'           # Git status
    abbr -a ga  'git add'              # Stage file
    abbr -a gaa 'git add -A'           # Stage all files
    abbr -a gc  'git commit -m'        # Commit with message
    abbr -a gp  'git push'             # Push commits
    abbr -a gpl 'git pull'             # Pull changes
    abbr -a gd  'git diff'             # Show diff
    abbr -a gl  'git log --oneline --graph --decorate' # Pretty one-line git log
    abbr -a gco 'git checkout'

    # --- [E] QUICK ACCESS TO CONFIG DIRECTORIES ---
    abbr -a cf-hypr  'cd ~/.config/hypr/custom/'          # Hyprland custom directory
    abbr -a cf-fish  'nvim ~/.config/fish/config.fish'     # Edit this fish config
    abbr -a cf-kitty 'nvim ~/.config/kitty/kitty.conf'     # Edit Kitty config
    abbr -a cf-fastfetch 'nvim ~/.config/fastfetch/config.jsonc'
    abbr -a cf-starship 'nvim ~/.config/starship.toml'
    abbr -a cf-ii        'nvim ~/.config/illogical-impulse/config.json'
    abbr -a cf-lock      'nvim ~/.config/hypr/hyprlock.conf'
    abbr -a cf-sddm      'sudo nvim /usr/share/sddm/themes/silent/configs/default.conf'
    abbr -a cd-wsp       'cd ~/Workspace'
    abbr -a cd-theme     'cd ~/Pictures/Theme'
    abbr -a cd-wall      'cd ~/Pictures/Wallpapers'
    abbr -a cd-preset    'cd ~/.config/illogical-impulse/presets'
    abbr -a sddm-test    '/usr/share/sddm/themes/silent/test.sh'
    abbr -a cmds         'shortcuts'

    # --- [F] AGY SHORTCUTS
    abbr -a agy-dsp 'cd ~/Workspace/Data/Chat && agy --dangerously-skip-permissions'
    abbr -a sudo-agy-dsp 'cd ~/Workspace/Data/Chat && sudo $HOME/.local/bin/agy --dangerously-skip-permissions'
end


# ==============================================================================
# 4. TRADITIONAL ALIASES (`alias` - SIMILAR TO BASH/ZSH)
# ==============================================================================
# Use for short commands that should retain their name when executed:
alias grep="grep --color=auto"
alias cp="cp -iv"                      # Prompt before overwrite
alias mv="mv -iv"
alias rm="rm -Iv"                      # Prompt when removing more than 3 files
alias c="clear && fastfetch"
alias off="poweroff"
alias fan="sensors dell_smm-isa-00de"

# ==============================================================================
# 5. HELPFUL CUSTOM FUNCTIONS
# ==============================================================================

# Create a directory and immediately navigate into it:
# Usage: take <directory_name>
function take
    mkdir -p $argv && cd $argv
end

# Reload fish configuration immediately without restarting terminal:
# Usage: reload
function reload
    source ~/.config/fish/config.fish
    brightnessctl -r
    echo "Fish configuration reloaded successfully!"
end

# Clean orphaned packages on Arch/CachyOS:
# Usage: cleanup
function cleanup
    set -l orphans (pacman -Qtdq)
    if test -n "$orphans"
        sudo pacman -Rns $orphans
    else
        echo "System is clean, no orphaned packages found!"
    end
end

# Create C++ competitive programming files (.cpp, .inp, .out) from a template:
# Usage:
#   makeprj --set-form-path ~/Workspace/form.txt
#   makeprj --get-form-path
#   makeprj bai1 [bai2 ...]
function mkprj --description "Create .cpp (from template), .inp, and .out files"
    argparse 'h/help' 'f/force' 'set-form-path=' 'get-form-path' -- $argv
    or return 1

    if set -q _flag_help
        echo "Usage:"
        echo "  mkprj --set-form-path <template>   Save the template file path"
        echo "  mkprjkprj --get-form-path              Show the current template file path"
        echo "  mkprj [-f|--force] <name1> [name2] Create <name>.cpp, <name>.inp, <name>.out"
        if set -q MAKEPRJ_FORM_PATH
            echo "Current template: $MAKEPRJ_FORM_PATH"
        end
        return 0
    end

    if set -q _flag_set_form_path
        set -l resolved (path resolve -- "$_flag_set_form_path")
        if test -d "$resolved"
            echo "Error: '$resolved' is a directory; please point to a template file (e.g. form.txt)." >&2
            return 1
        end
        set -U MAKEPRJ_FORM_PATH "$resolved"
        echo "Template path set to: $MAKEPRJ_FORM_PATH"
        if not test -f "$MAKEPRJ_FORM_PATH"
            echo "Warning: '$MAKEPRJ_FORM_PATH' does not exist yet." >&2
        end
        return 0
    end

    if set -q _flag_get_form_path
        if set -q MAKEPRJ_FORM_PATH
            echo "Current template: $MAKEPRJ_FORM_PATH"
        else
            echo "No template path set. Run: mkprj --set-form-path <file_path>"
        end
        return 0
    end

    if test (count $argv) -eq 0
        mkprj --help
        return 1
    end

    if not set -q MAKEPRJ_FORM_PATH; or not test -f "$MAKEPRJ_FORM_PATH"
        echo "Error: No valid template file configured (current: '$MAKEPRJ_FORM_PATH')." >&2
        echo "Run: mkprj --set-form-path <template_file_path>" >&2
        return 1
    end

    for item in $argv
        set -l base (string replace -r '\.cpp$' '' -- "$item")
        set -l parent (path dirname -- "$base")
        if test "$parent" != "."
            mkdir -p -- "$parent"
        end

        set -l cpp_file "$base.cpp"
        if test -e "$cpp_file"; and not set -q _flag_force
            echo "Skipped $cpp_file (already exists, use -f to overwrite)"
        else
            command cp -- "$MAKEPRJ_FORM_PATH" "$cpp_file"
            or return 1
            echo "Created $cpp_file (from $MAKEPRJ_FORM_PATH)"
        end

        for ext in inp out
            set -l data_file "$base.$ext"
            if not test -e "$data_file"
                command touch -- "$data_file"
                or return 1
                echo "Created $data_file"
            else
                echo "Kept $data_file (already exists)"
            end
        end
    end
end

function tv-mirror
    # Set your primary monitor name here (replace eDP-1 if your PC uses DP-1 or HDMI-A-2)
    set -l main_monitor "eDP-1"

    # Check if the target display port name was provided
    if test (count $argv) -eq 0
        echo "Error: Please provide the target output port name (e.g., tv-mirror HDMI-A-1)" >&2
        echo "Connected monitors:"
        hyprctl monitors all | grep "Monitor"
        return 1
    end

    set -l target_monitor $argv[1]
    set -l lua_target (string replace -a '\\' '\\\\' -- "$target_monitor" | string replace -a '"' '\\"')
    set -l lua_main (string replace -a '\\' '\\\\' -- "$main_monitor" | string replace -a '"' '\\"')

    # If 'off' is passed as the second argument, restore default extend mode
    if test (count $argv) -ge 2; and test "$argv[2]" = "off"
        hyprctl eval "hl.monitor({ output = \"$lua_target\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"\" })"
        and echo "Mirroring disabled; switched $target_monitor to Extend mode."
    else
        hyprctl eval "hl.monitor({ output = \"$lua_target\", mode = \"preferred\", position = \"auto\", scale = 1, mirror = \"$lua_main\" })"
        and echo "Mirroring $main_monitor to $target_monitor."
    end
end

# ==============================================================================
# 6. PRESET & THEME CUSTOMIZATION SHORTCUTS
# ==============================================================================

# Update a JSON file cleanly via jq without corrupting formatting/quoting
function _json_set --description "Internal helper: update JSON file with jq filter"
    set -l file $argv[1]
    set -l filter $argv[2]
    set -l tmp (mktemp)
    or return 1
    if jq $argv[3..-1] "$filter" "$file" > "$tmp"
        command mv -f "$tmp" "$file"
    else
        command rm -f "$tmp"
        return 1
    end
end

# Manage Quickshell / illogical-impulse presets from the CLI
function preset --description "Manage Quickshell presets (ls, save, apply, rm, rename, export, import)"
    set -l script ~/.config/quickshell/end4-pC/scripts/presets.sh
    set -l presets_dir ~/.config/illogical-impulse/presets

    if test (count $argv) -eq 0; or contains -- "$argv[1]" -h --help help
        echo "Usage:"
        echo "  preset ls                        List local presets"
        echo "  preset save <name> [desc]        Save current config as preset"
        echo "  preset apply <name>              Apply a local preset"
        echo "  preset rm <name>                 Remove a local preset"
        echo "  preset rename <old> <new>        Rename a local preset"
        echo "  preset export <name>             Export preset to zip"
        echo "  preset import <file.zip>         Import preset from zip"
        return 0
    end

    switch $argv[1]
        case ls list
            if test -d "$presets_dir"
                for f in "$presets_dir"/*.json
                    test -f "$f"; and path change-extension '' (path basename -- "$f")
                end
            end
        case save
            if test (count $argv) -lt 2
                echo "Usage: preset save <name> [description]" >&2
                return 1
            end
            bash "$script" --save $argv[2..-1]
        case apply load
            if test (count $argv) -lt 2
                echo "Usage: preset apply <name>" >&2
                return 1
            end
            bash "$script" --apply "$argv[2]"
        case rm remove delete
            if test (count $argv) -lt 2
                echo "Usage: preset rm <name>" >&2
                return 1
            end
            bash "$script" --remove "$argv[2]"
        case rename mv
            if test (count $argv) -lt 3
                echo "Usage: preset rename <old_name> <new_name>" >&2
                return 1
            end
            bash "$script" --rename "$argv[2]" "$argv[3]"
        case export
            if test (count $argv) -lt 2
                echo "Usage: preset export <name>" >&2
                return 1
            end
            bash "$script" --export-zip "$argv[2]"
        case import
            if test (count $argv) -lt 2
                echo "Usage: preset import <zip_path>" >&2
                return 1
            end
            bash "$script" --import-zip (path resolve -- "$argv[2]")
        case '*'
            echo "Unknown subcommand: $argv[1]" >&2
            preset --help
            return 1
    end
end

# Change desktop wallpaper & regenerate colors via Quickshell switchwall.sh
function set-wall --description "Set desktop wallpaper (or open picker if no file given)"
    set -l script ~/.config/quickshell/end4-pC/scripts/colors/switchwall.sh
    if test (count $argv) -eq 0
        bash "$script"
        return $status
    end
    set -l img (path resolve -- "$argv[1]")
    if not test -f "$img"
        echo "Error: File not found: $img" >&2
        return 1
    end
    bash "$script" --image "$img"
end

# Change fastfetch logo image
function set-fastfetch --description "Set fastfetch logo image"
    if test (count $argv) -eq 0
        echo "Usage: set-fastfetch <image_path>" >&2
        return 1
    end
    set -l img (path resolve -- "$argv[1]")
    if not test -f "$img"
        echo "Error: File not found: $img" >&2
        return 1
    end
    _json_set ~/.config/fastfetch/config.jsonc '.logo.source = $img' --arg img "$img"
    and echo "Fastfetch logo updated -> $img"
end

# Change lockscreen image (updates BOTH Quickshell background.lockWall and Hyprlock)
# and/or toggle Quickshell vs Hyprlock
function set-lock --description "Set lockscreen image (Quickshell + Hyprlock) or toggle --hyprlock on|off"
    set -l hyprlock_conf ~/.config/hypr/hyprlock.conf
    set -l ii_conf ~/.config/illogical-impulse/config.json

    if test (count $argv) -eq 0; or contains -- "$argv[1]" -h --help
        echo "Usage:"
        echo "  set-lock <image_path>            Set lockscreen image (Quickshell lockWall + Hyprlock)"
        echo "  set-lock --same                  Use same wallpaper as desktop on Quickshell lockscreen"
        echo "  set-lock --hyprlock on|off       Switch lockscreen between Hyprlock (on) and Quickshell (off)"
        return 0
    end

    if test "$argv[1]" = "--same"
        _json_set "$ii_conf" '.background.lockWall = ""'
        and echo "Quickshell lockscreen set to follow desktop wallpaper (lockWall = \"\")."
        return $status
    end

    if test "$argv[1]" = "--hyprlock"
        switch "$argv[2]"
            case on true 1
                _json_set "$ii_conf" '.lock.useHyprlock = true'
                and echo "Lockscreen set to: Hyprlock"
            case off false 0
                _json_set "$ii_conf" '.lock.useHyprlock = false'
                and echo "Lockscreen set to: Quickshell"
            case '*'
                echo "Usage: set-lock --hyprlock on|off" >&2
                return 1
        end
        return $status
    end

    set -l img (path resolve -- "$argv[1]")
    if not test -f "$img"
        echo "Error: File not found: $img" >&2
        return 1
    end
    _json_set "$ii_conf" '.background.lockWall = $img' --arg img "$img"
    or return 1

    python3 -c '
import re, sys
conf, img = sys.argv[1], sys.argv[2]
text = open(conf, encoding="utf-8").read()
new_text, n = re.subn(
    r"(background\s*\{[^}]*?\bpath\s*=\s*)[^\n]*",
    lambda m: m.group(1) + img,
    text,
    count=1,
    flags=re.DOTALL,
)
if n == 0:
    sys.exit("Error: background.path not found in " + conf)
open(conf, "w", encoding="utf-8").write(new_text)
' "$hyprlock_conf" "$img"
    and echo "Lockscreen image updated (Quickshell lockWall + Hyprlock) -> $img"
end

# Change or list SDDM silent theme login/lock background
function set-sddm --description "List or set SDDM silent theme background (skips copy if already present)"
    set -l bg_dir /usr/share/sddm/themes/silent/backgrounds
    set -l sddm_conf /usr/share/sddm/themes/silent/configs/default.conf

    if test (count $argv) -gt 0; and contains -- "$argv[1]" -h --help
        echo "Usage:"
        echo "  set-sddm                         List current and available SDDM backgrounds"
        echo "  set-sddm <name_in_backgrounds>   Switch to an existing image/video (no copy)"
        echo "  set-sddm <image_or_video_path>   Copy (if new/changed) and set SDDM background"
        return 0
    end

    if test (count $argv) -eq 0; or contains -- "$argv[1]" -l --list
        set -l current (sed -n 's/^[[:space:]]*background[[:space:]]*=[[:space:]]*//p' "$sddm_conf" | head -n1 | string trim -c "\"'")
        echo "Current SDDM background: $current"
        echo "Available in $bg_dir:"
        for f in "$bg_dir"/*
            test -f "$f"; or continue
            set -l b (basename -- "$f")
            string match -qr '\.sh$' -- "$b"; and continue
            if test "$b" = "$current"
                echo "  * $b (current)"
            else
                echo "  - $b"
            end
        end
        return 0
    end

    set -l arg "$argv[1]"
    set -l src ""
    set -l fname ""
    set -l need_copy 0

    if test -f "$arg"
        set src (path resolve -- "$arg")
        set fname (basename -- "$src")
        if test -f "$bg_dir/$fname"; and cmp -s -- "$src" "$bg_dir/$fname"
            echo "Already exists in $bg_dir/$fname (skipping copy)"
        else
            set need_copy 1
        end
    else if not string match -q '*/*' -- "$arg"; and test -f "$bg_dir/$arg"
        set fname "$arg"
        echo "Using existing SDDM background (skipping copy): $bg_dir/$fname"
    else
        echo "Error: File not found locally or in $bg_dir: $arg" >&2
        return 1
    end

    if test $need_copy -eq 1
        sudo cp -- "$src" "$bg_dir/$fname"
        or return 1
    end

    set -l already_set (python3 -c '
import re, sys
conf, fname = sys.argv[1], sys.argv[2]
text = open(conf, encoding="utf-8").read()
matches = re.findall(r"^\s*background\s*=\s*(.+?)\s*$", text, flags=re.MULTILINE)
if not matches:
    sys.exit(2)
print("yes" if all(m == f"\"{fname}\"" for m in matches) else "no")
' "$sddm_conf" "$fname")
    or begin
        echo "Error: background key not found in $sddm_conf" >&2
        return 1
    end

    if test "$already_set" = "yes"
        echo "SDDM background already set -> $bg_dir/$fname"
        return 0
    end

    sudo python3 -c '
import re, sys
conf, fname = sys.argv[1], sys.argv[2]
text = open(conf, encoding="utf-8").read()
new_text, n = re.subn(
    r"^(\s*background\s*=\s*).*$",
    lambda m: m.group(1) + f"\"{fname}\"",
    text,
    flags=re.MULTILINE,
)
if n == 0:
    sys.exit("Error: background key not found in " + conf)
open(conf, "w", encoding="utf-8").write(new_text)
' "$sddm_conf" "$fname"
    and echo "SDDM background updated -> $bg_dir/$fname"
end

# Change SDDM silent theme user avatar (/usr/share/sddm/faces/<user>.face.icon)
function set-sddm-avatar --description "Set SDDM user avatar (or --sync from Quickshell profile)"
    set -l face_file "/usr/share/sddm/faces/$USER.face.icon"
    set -l ii_conf ~/.config/illogical-impulse/config.json

    if test (count $argv) -eq 0; or contains -- "$argv[1]" -h --help
        if test -f "$face_file"
            set -l dims (magick identify -format '%wx%h' -- "$face_file" 2>/dev/null)
            echo "Current SDDM avatar: $face_file ($dims)"
        else
            echo "Current SDDM avatar: (not set: $face_file)"
        end
        echo "Usage:"
        echo "  set-sddm-avatar <image_path>   Crop (1:1, 256x256) and set SDDM avatar for $USER"
        echo "  set-sddm-avatar --sync         Sync SDDM avatar from Quickshell profile (or ~/.face)"
        return 0
    end

    set -l img ""
    if test "$argv[1]" = "--sync"
        if test -f "$ii_conf"
            set img (jq -r '.profile.avatarPicture // ""' "$ii_conf")
        end
        if test -z "$img"; or not test -f "$img"
            set img ~/.face
        end
    else
        set img "$argv[1]"
    end

    set img (path resolve -- "$img")
    if not test -f "$img"
        echo "Error: File not found: $img" >&2
        return 1
    end

    set -l tmp (mktemp --suffix=.jpg)
    or return 1

    if not magick "$img" -auto-orient -gravity center -crop 1:1 +repage -resize 256x256 "$tmp"
        rm -f -- "$tmp"
        return 1
    end

    if test -f "$face_file"
        sudo cp -f -- "$face_file" "$face_file.bkp"
        or begin
            rm -f -- "$tmp"
            return 1
        end
    end

    sudo install -m 644 -- "$tmp" "$face_file"
    set -l rc $status
    rm -f -- "$tmp"

    if test $rc -eq 0
        echo "SDDM avatar updated -> $face_file (from $img)"
    end
    return $rc
end

# View or change icon theme (synced with Quickshell + KDE/Dolphin)
function set-icon --description "List or set system icon theme (synced with Quickshell & KDE)"
    set -l ii_conf ~/.config/illogical-impulse/config.json
    set -l mgr ~/.config/quickshell/end4-pC/scripts/theming/icon-theme-manager.sh
    set -l sys ~/.config/quickshell/end4-pC/scripts/system-appearance.sh

    if test (count $argv) -eq 0
        echo "Current icon theme: "(jq -r '.appearance.icons.theme // "unknown"' "$ii_conf")
        echo "Available themes:"
        bash "$sys" --list-icons | sed 's/^/  - /'
        return 0
    end

    set -l theme "$argv[1]"
    _json_set "$ii_conf" '.appearance.icons.theme = $t' --arg t "$theme"
    and bash "$mgr" --sync --apply --source manual --mode dark
    and echo "Icon theme updated -> $theme"
end

# Show current preset/theme paths & settings at a glance
function theme-status --description "Show current wallpaper, fastfetch, lockscreen, SDDM, and icon settings"
    set -l ii_conf ~/.config/illogical-impulse/config.json
    echo "Wallpaper  : "(jq -r '.background.wallpaperPath // "(unset)"' "$ii_conf")
    echo "Fastfetch  : "(jq -r '.logo.source // "(unset)"' ~/.config/fastfetch/config.jsonc)
    echo "UseHyprlock: "(jq -r '.lock.useHyprlock // false' "$ii_conf")
    echo "QS LockWall: "(set -l lw (jq -r '.background.lockWall // ""' "$ii_conf"); test -n "$lw"; and echo "$lw"; or echo "(same as Wallpaper)")
    echo "Hyprlock   : "(sed -n 's/^[[:space:]]*path[[:space:]]*=[[:space:]]*//p' ~/.config/hypr/hyprlock.conf | head -n1)
    echo "SDDM bg    : "(sed -n 's/^[[:space:]]*background[[:space:]]*=[[:space:]]*//p' /usr/share/sddm/themes/silent/configs/default.conf | head -n1)
    echo "Icon theme : "(jq -r '.appearance.icons.theme // "(unset)"' "$ii_conf")
    echo "GTK_IM_MOD : "(test -n "$GTK_IM_MODULE"; and echo "$GTK_IM_MODULE"; or echo "(unset - OK)")
end

# List all custom abbreviations, aliases, and functions defined in config.fish
function shortcuts --description "Show all custom abbr, alias, and functions (optional filter or --all)"
    if test "$argv[1]" = "--all"
        echo "=== LIVE ABBREVIATIONS ==="
        abbr --show
        echo ""
        echo "=== LIVE ALIASES ==="
        alias
        return 0
    end

    set -l query ""
    if test (count $argv) -gt 0
        if contains -- "$argv[1]" -h --help
            echo "Usage: shortcuts [filter|--all]"
            return 0
        end
        set query "$argv[1]"
    end

    python3 -c '
import re, sys
from pathlib import Path

conf = Path("~/.config/fish/config.fish").expanduser()
query = sys.argv[1].lower() if len(sys.argv) > 1 else ""

abbrs, aliases, funcs = [], [], []
abbr_re = re.compile(r"^\s*abbr\s+(?:-\S+\s+)*([A-Za-z0-9_.-]+)\s+((?:\"[^\"]*\"|\x27[^\x27]*\x27|\S+))(?:\s+#\s*(.*))?$")
alias_re = re.compile(r"^\s*alias\s+([A-Za-z0-9_.-]+)=((?:\"[^\"]*\"|\x27[^\x27]*\x27|\S+))(?:\s+#\s*(.*))?$")
func_re = re.compile(r"^\s*function\s+([A-Za-z0-9_.-]+)(.*)$")
desc_re = re.compile(r"--description\s+([\"\x27])(.*?)\1")

for line in conf.read_text(encoding="utf-8").splitlines():
    if m := abbr_re.match(line):
        name, val, comment = m.group(1), m.group(2).strip("\"\x27"), (m.group(3) or "").strip()
        abbrs.append((name, val, comment))
    elif m := alias_re.match(line):
        name, val, comment = m.group(1), m.group(2).strip("\"\x27"), (m.group(3) or "").strip()
        aliases.append((name, val, comment))
    elif m := func_re.match(line):
        name, rest = m.group(1), m.group(2)
        if name == "fish_greeting" or name.startswith("_"):
            continue
        dm = desc_re.search(rest)
        desc = dm.group(2) if dm else ""
        funcs.append((name, desc))

def match(items):
    if not query:
        return items
    return [it for it in items if any(query in field.lower() for field in it)]

def show_section(title, items):
    items = match(items)
    if not items:
        return
    print(f"\n\033[1;36m{title}\033[0m")
    for it in items:
        if len(it) == 3:
            name, val, comment = it
            note = f"  \033[2m# {comment}\033[0m" if comment else ""
            print(f"  \033[1;32m{name:<14}\033[0m -> {val}{note}")
        else:
            name, desc = it
            note = desc if desc else "(custom function)"
            print(f"  \033[1;33m{name:<14}\033[0m {note}")

show_section("ABBREVIATIONS (abbr)", abbrs)
show_section("ALIASES (alias)", aliases)
show_section("CUSTOM FUNCTIONS", funcs)
print()
' "$query"
end
