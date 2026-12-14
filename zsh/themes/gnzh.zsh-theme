# Based on bira theme

setopt prompt_subst

() {

local PR_USER PR_USER_OP PR_PROMPT PR_HOST

# Check the UID
if [[ $UID -ne 0 ]]; then # normal user
  PR_USER='%F{7}%n%f'
  PR_USER_OP='%F{7}%#%f'
  PR_PROMPT='%F{4}➤ %f'
else # root (vermelho fixo, para continuar sendo um alerta)
  PR_USER='%F{#f7768e}%n%f'
  PR_USER_OP='%F{#f7768e}%#%f'
  PR_PROMPT='%F{#f7768e}➤ %f'
fi

if [[ -n "$SSH_CLIENT"  ||  -n "$SSH2_CLIENT" ]]; then
  PR_HOST='%F{4}%M%f' # SSH
else
  PR_HOST='%F{4}%m%f' # no SSH
fi


local return_code="%(?..%F{1}%? ↵%f)"

local user_host="${PR_USER}%F{6}組織${PR_HOST}"
local current_dir="%B%F{6}${PWD/#$HOME/  }%f%b"
local git_branch='$(git_prompt_info)'
local venv_prompt='$(virtualenv_prompt_info)' 

PROMPT="╭─${venv_prompt}${user_host} ${current_dir} \$(ruby_prompt_info) ${git_branch}
╰─$PR_PROMPT "
RPROMPT="${return_code}"

ZSH_THEME_GIT_PROMPT_PREFIX="%F{3}‹"
ZSH_THEME_GIT_PROMPT_SUFFIX="› %f"
ZSH_THEME_RUBY_PROMPT_PREFIX="%F{5}‹"
ZSH_THEME_RUBY_PROMPT_SUFFIX="›%f"
ZSH_THEME_VIRTUALENV_PREFIX="%F{5}("
ZSH_THEME_VIRTUALENV_SUFFIX=")%f "

}
