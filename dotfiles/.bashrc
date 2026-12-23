# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
[[ $- == *i* ]] || return

# Already being sourced further up the stack: Debian's ~/.profile sources recurse until the shell hangs.
[[ " ${BASH_SOURCE[*]:1} " == *"/.bashrc "* ]] && return

# don't put duplicate lines in the history. See bash(1) for more options
# ... or force ignoredups and ignorespace
HISTCONTROL=ignoredups:ignorespace

# Ignore specific trivial commands
HISTIGNORE="ls *:history:cd:cd -:exit"

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=999999
HISTFILESIZE=999999

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# Ignore specific trivial commands
HISTIGNORE="ls *:history:cd:cd -:exit"

# Add timestamp to each entry
HISTTIMEFORMAT="%F %T: "

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "$debian_chroot" ] && [ -r /etc/debian_chroot ]; then
  debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
*color) color_prompt=yes ;;
alacritty) color_prompt=yes ;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
  if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
    # We have color support; assume it's compliant with Ecma-48
    # (ISO/IEC-6429). (Lack of such support is extremely rare, and such
    # a case would tend to support setf rather than setaf.)
    color_prompt=yes
  else
    color_prompt=
  fi
fi

# Set color prompt
if [ "$color_prompt" = yes ]; then
  # user@host is green, red when running as root
  if [ "$(id -u)" -eq 0 ]; then user_color=31; else user_color=32; fi
  # Load starship prompt if starship is installed:
  command -v starship >/dev/null &&
    eval "$(starship init bash)" ||
    PS1='\[\033[90m\]\D{%Y-%m-%d %H:%M:%S} \[\033['"$user_color"'m\]\u@\H \[\033[34m\]\w\[\033[33m\]$(b=$(git branch --show-current 2>/dev/null); [ -n "$b" ] && printf " [%s]" "$b")\[\033[00m\]\$ '
  unset user_color
else
  PS1='${debian_chroot:+($debian_chroot)}\u@\H:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm* | rxvt*)
  PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
  ;;
*) ;;
esac

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f "$HOME/.bash_aliases" ]; then
  source "$HOME/.bash_aliases"
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if [ -f /etc/bash_completion ] && ! shopt -oq posix; then
  source /etc/bash_completion
fi

# Add local bin to path if it exists
[[ -d $HOME/.local/bin && ":$PATH:" != *":$HOME/.local/bin:"* ]] && PATH="$PATH:$HOME/.local/bin"

# Add go bin to path if it exists
[[ -d /usr/local/go/bin ]] && PATH="$PATH:/usr/local/go/bin"

# Go config
[[ -d "$HOME/go/bin" ]] && PATH="$PATH:$HOME/go/bin"

# Cargo config
[[ -f "$HOME/.cargo/env" ]] && source "$HOME/.cargo/env"

# Init custom scripts
[[ -f "$HOME/.config/scripts/_aliases" ]] && source "$HOME/.config/scripts/_aliases"

# Skipped when ~/.profile is already up the stack (a login shell's ~/.profile
# sourced this file), so it runs once per shell.
[[ -f "$HOME/.profile" && " ${BASH_SOURCE[*]:1} " != *"/.profile "* ]] && source "$HOME/.profile"

# Load exceutable scripts and add to PATH
[[ -d "$HOME/.config/scripts" ]] && PATH="$PATH:$HOME/.config/scripts"
# shims win over the real binaries (bare `claude` runs profile one)
[[ -d "$HOME/.config/scripts/shims" ]] && PATH="$HOME/.config/scripts/shims:$PATH"

# Kubectl aliases based on shell
# Based on https://github.com/ahmetb/kubectl-aliases
[[ -f "$HOME/.config/scripts/kubectl-aliases/.kubectl_aliases" ]] && source "$HOME/.config/scripts/kubectl-aliases/.kubectl_aliases"

# Autocompletion

# Load zoxide if installed:
command -v zoxide >/dev/null && eval "$(zoxide init bash)"

# Load Atuin history lookup plugin if installed:
command -v atuin >/dev/null && eval "$(atuin init bash)"

# init atuin completions
command -v atuin >/dev/null && eval "$(atuin gen-completions --shell bash)"

# init talosctl
command -v talosctl >/dev/null && eval "$(talosctl completion bash)"

# init cilium
command -v cilium >/dev/null && eval "$(cilium completion bash)"

# init hubble
command -v hubble >/dev/null && eval "$(hubble completion bash)"

# init netbird
command -v netbird >/dev/null && eval "$(netbird completion bash)"

# init herdr
command -v herdr >/dev/null && eval "$(herdr completion bash)"

# Start herdr if installed, otherwise tmux
if command -v herdr >/dev/null 2>&1; then
  [[ -f "$HOME/.config/scripts/start_herdr" ]] && source "$HOME/.config/scripts/start_herdr" && start_herdr
else
  [[ -f "$HOME/.config/scripts/start_tmux" ]] && source "$HOME/.config/scripts/start_tmux" && start_tmux
fi

# init nvm (guarded: no-op where it isn't installed)
[[ -f "$HOME/.local/bin/env" ]] && . "$HOME/.local/bin/env"
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"

# Wayland clipboard
if [[ -z "${WAYLAND_DISPLAY:-}" && -S "/run/user/$(id -u)/wayland-1" ]]; then
  export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
  export WAYLAND_DISPLAY=wayland-1
fi

# bun (guarded: no-op where it isn't installed)
if [[ -d "$HOME/.bun" ]]; then
  export BUN_INSTALL="$HOME/.bun"
  export PATH="$BUN_INSTALL/bin:$PATH"
fi
