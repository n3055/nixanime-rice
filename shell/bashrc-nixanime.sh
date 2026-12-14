# Interactive shell styling (NixAnime)
# Source this snippet from ~/.bashrc:
#   [ -f "$HOME/.config/nixanime/bashrc-nixanime.sh" ] && source "$HOME/.config/nixanime/bashrc-nixanime.sh"

if [[ $- == *i* ]]; then
  alias ls='ls --color=auto'
  alias grep='grep --color=auto'

  __nixanime_git_branch() {
    local branch
    branch=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null)
    if [[ -n "$branch" ]]; then
      printf ' \001\e[38;2;217;119;255m\002(%s)\001\e[0m\002' "$branch"
    fi
  }

  __nixanime_prompt() {
    local exit_code=$?
    local arrow_color
    local host_label="${NIXANIME_HOST_LABEL:-\h}"
    if [[ $exit_code -eq 0 ]]; then
      arrow_color='\[\e[38;2;56;216;248m\]'
    else
      arrow_color='\[\e[38;2;255;69;107m\]'
    fi
    PS1="\[\e[38;2;255;69;107m\]◈ \[\e[1;38;2;238;242;255m\]\u\[\e[0;38;2;102;110;136m\]@\[\e[38;2;56;216;248m\]${host_label} \[\e[38;2;255;188;88m\]\w\$(__nixanime_git_branch)\n${arrow_color}❯\[\e[0m\] "
  }

  PROMPT_COMMAND=__nixanime_prompt
fi
