typeset -g POWERLEVEL9K_MODE=nerdfont-v3
typeset -g POWERLEVEL9K_LEFT_PROMPT_ELEMENTS=(
  kubecontext dir vcs my_python php_version nix_shell command_execution_time
  newline context prompt_char
)
typeset -g POWERLEVEL9K_RIGHT_PROMPT_ELEMENTS=()
typeset -g POWERLEVEL9K_PROMPT_ADD_NEWLINE=true
typeset -g POWERLEVEL9K_BACKGROUND=
typeset -g POWERLEVEL9K_{LEFT,RIGHT}_{LEFT,RIGHT}_WHITESPACE=
typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SUBSEGMENT_SEPARATOR=
typeset -g POWERLEVEL9K_{LEFT,RIGHT}_SEGMENT_SEPARATOR=
typeset -g POWERLEVEL9K_LEFT_PROMPT_LAST_SEGMENT_END_SYMBOL=
typeset -g POWERLEVEL9K_VISUAL_IDENTIFIER_EXPANSION=

typeset -g POWERLEVEL9K_KUBECONTEXT_CLASSES=('(default|k3d-knative|k3d-fastapicloud|k8s-lab|wooper)(|/*)' HIDDEN '*' DEFAULT)
typeset -g POWERLEVEL9K_KUBECONTEXT_HIDDEN_CONTENT_EXPANSION=
typeset -g POWERLEVEL9K_KUBECONTEXT_DEFAULT_CONTENT_EXPANSION='%f[%B%F{red} ${P9K_KUBECONTEXT_CLOUD_CLUSTER:-$P9K_KUBECONTEXT_NAME}%b%f] '

typeset -g POWERLEVEL9K_SHORTEN_STRATEGY=
typeset -g POWERLEVEL9K_DIR_SHOW_WRITABLE=true
typeset -g POWERLEVEL9K_DIR_CONTENT_EXPANSION='%B%F{cyan}%8~%b%f '
typeset -g POWERLEVEL9K_DIR_NOT_WRITABLE_CONTENT_EXPANSION='%B%F{cyan}%8~%F{red} 󰌾%b%f '

typeset -g POWERLEVEL9K_VCS_DISABLE_GITSTATUS_FORMATTING=true
typeset -g POWERLEVEL9K_VCS_CONTENT_EXPANSION='${$((my_git_formatter()))+${my_git_format}}'
typeset -g POWERLEVEL9K_VCS_UNSTAGED_MAX_NUM=-1

function my_git_formatter() {
  emulate -L zsh
  local branch=${VCS_STATUS_LOCAL_BRANCH:-${VCS_STATUS_TAG:-${VCS_STATUS_COMMIT[1,7]}}}
  local s=
  (( VCS_STATUS_NUM_CONFLICTED )) && s+='='
  (( VCS_STATUS_NUM_STAGED_DELETED + VCS_STATUS_NUM_UNSTAGED_DELETED )) && s+='✘'
  (( VCS_STATUS_NUM_UNSTAGED > VCS_STATUS_NUM_UNSTAGED_DELETED )) && s+='!'
  (( VCS_STATUS_NUM_STAGED )) && s+='+'
  (( VCS_STATUS_NUM_UNTRACKED )) && s+='?'
  if (( VCS_STATUS_COMMITS_AHEAD && VCS_STATUS_COMMITS_BEHIND )); then s+='⇕'
  elif (( VCS_STATUS_COMMITS_AHEAD )); then s+='⇡'
  elif (( VCS_STATUS_COMMITS_BEHIND )); then s+='⇣'
  fi
  [[ -n $s ]] && s="%B%F{red}[$s]%b%f"
  typeset -g my_git_format="%f[%B%F{magenta} ${branch//\%/%%}%b%f]$s"
}

functions -M my_git_formatter 2>/dev/null

function prompt_my_python() {
  emulate -L zsh -o extended_glob
  local -a markers=((pyproject.toml|requirements.txt|.python-version|setup.py|Pipfile|tox.ini|*.py)(N[1]))
  [[ -n $VIRTUAL_ENV || -n $markers ]] || return
  local py=${commands[python3]:-$commands[python]}
  [[ -n $py ]] || return
  if [[ ${py:A} != $_my_python_bin ]]; then
    typeset -g _my_python_bin=${py:A}
    typeset -g _my_python_version=${${(z)$($py --version 2>&1)}[2]}
  fi
  local venv=${VIRTUAL_ENV:t}
  p10k segment -t "%f[%B%F{yellow} v${_my_python_version}${venv:+($venv)}%b%f]"
}

typeset -g POWERLEVEL9K_PHP_VERSION_PROJECT_ONLY=true
typeset -g POWERLEVEL9K_PHP_VERSION_CONTENT_EXPANSION='%f[%B%F{147} v${P9K_CONTENT}%b%f]'

# p10k shadows $name with a local while rendering
typeset -g _my_nix_shell_name=$name
typeset -g POWERLEVEL9K_NIX_SHELL_CONTENT_EXPANSION='%f[%B%F{blue} ${_my_nix_shell_name}%b%f]'

typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_THRESHOLD=2
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_PRECISION=0
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_FORMAT='d h m s'
typeset -g POWERLEVEL9K_COMMAND_EXECUTION_TIME_CONTENT_EXPANSION='%f[%B%F{yellow}⏱ ${P9K_CONTENT// /}%b%f]'

typeset -g POWERLEVEL9K_ALWAYS_SHOW_CONTEXT=true
typeset -g POWERLEVEL9K_CONTEXT_TEMPLATE='%B%F{blue}%m%b%f '
typeset -g POWERLEVEL9K_CONTEXT_{REMOTE,REMOTE_SUDO,ROOT}_TEMPLATE='%B%F{yellow}%n%b%f %B%F{blue}%m%b%f '

typeset -g POWERLEVEL9K_PROMPT_CHAR_OK_{VIINS,VIOWR,VIVIS}_CONTENT_EXPANSION='%B%F{red}❯%F{yellow}❯%F{green}❯%b%f'
typeset -g POWERLEVEL9K_PROMPT_CHAR_ERROR_{VIINS,VIOWR,VIVIS}_CONTENT_EXPANSION='%B%F{red}❯❯❯%b%f'
typeset -g POWERLEVEL9K_PROMPT_CHAR_{OK,ERROR}_VICMD_CONTENT_EXPANSION='%B%F{green}❮%F{yellow}❮%F{red}❮%b%f'
typeset -g POWERLEVEL9K_PROMPT_CHAR_LEFT_{LEFT,RIGHT}_WHITESPACE=
