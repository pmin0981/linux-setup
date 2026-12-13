# ==============================================================================
#                  CACHYOS / HYPRLAND - FISH CONFIGURATION
#                     Config file: ~/.config/fish/config.fish
# ==============================================================================

# 1. LOAD DEFAULT CACHYOS CONFIG & SYSTEM PATH
if test -f /usr/share/cachyos-fish-config/cachyos-config.fish
    source /usr/share/cachyos-fish-config/cachyos-config.fish
end

# User binary directories
fish_add_path ~/.local/bin
fish_add_path ~/.cargo/bin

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
    # --- [A] DIRECTORY NAVIGATION & FILE LISTING (Using modern eza) ---
    abbr -a l   'eza -lh --icons --group-directories-first'      # Detailed list with icons
    abbr -a la  'eza -lah --icons --group-directories-first'     # List all including hidden files
    abbr -a lt  'eza --tree --level=2 --icons'                   # Tree view 2 levels deep
    abbr -a ..  'cd ..'
    abbr -a ... 'cd ../..'
    abbr -a .... 'cd ../../..'

    # --- [B] PACKAGE & SYSTEM MANAGEMENT (Pacman & Yay on Arch/CachyOS) ---
    abbr -a p   'sudo pacman -S'       # Install official packages
    abbr -a pu  'sudo pacman -Syu'     # Update entire system
    abbr -a pr  'sudo pacman -Rns'     # Remove package with dependencies and unneeded files
    abbr -a ps  'pacman -Ss'           # Search package in official repos
    abbr -a y   'yay -S'               # Install package from AUR / Pacman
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

    # --- [F] AGY SHORTCUTS
    abbr -a agy-dsp 'cd ~/Workspace/Data/Chat && agy --dangerously-skip-permissions'
    abbr -a sudo-agy-dsp 'cd ~/Workspace/Data/Chat && sudo /home/davimin/.local/bin/agy --dangerously-skip-permissions'
end


# ==============================================================================
# 4. TRADITIONAL ALIASES (`alias` - SIMILAR TO BASH/ZSH)
# ==============================================================================
# Use for short commands that should retain their name when executed:
alias grep="grep --color=auto"
alias cp="cp -iv"                      # Prompt before overwrite
alias mv="mv -iv"
alias rm="rm -Iv"                      # Prompt when removing more than 3 files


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
        makeprj --help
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
        hyprctl monitors | grep "Monitor"
        return 1
    end

    set -l target_monitor $argv[1]

    # If 'off' is passed as the second argument, restore default extend mode
    if test (count $argv) -ge 2; and test "$argv[2]" = "off"
        hyprctl keyword monitor "$target_monitor, preferred, auto, 1"
        and echo "Mirroring disabled; switched $target_monitor to Extend mode."
    else
        hyprctl keyword monitor "$target_monitor, preferred, auto, 1, mirror, $main_monitor"
        and echo "Mirroring $main_monitor to $target_monitor."
    end
end
