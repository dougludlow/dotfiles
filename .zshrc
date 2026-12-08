# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# oh-my-zsh
export ZSH=$HOME/.oh-my-zsh

ZSH_THEME="powerlevel10k/powerlevel10k"

plugins=(aws brew direnv docker git kubectl nvm nx-completion vscode yarn zsh-autosuggestions zsh-syntax-highlighting)

autoload -Uz compinit promptinit && compinit && promptinit
source $ZSH/oh-my-zsh.sh

if [[ $OSTYPE == 'darwin'* ]]; then
  # SSH
  ssh-add --apple-use-keychain -q

  export GPG_TTY=$(tty)
  export KUBE_EDITOR="code-insiders -w"
fi

# keys
bindkey "\e\e[D" backward-word
bindkey "\e\e[C" forward-word

# pulumi
export PULUMI_SKIP_UPDATE_CHECK=true
if (( $+commands[pulumi] )); then
  source <(pulumi gen-completion zsh)
fi

[ -f ~/.env.secrets ] && source ~/.env.secrets

export PULUMI_CONFIG_PASSPHRASE=swell

# aws-sso-util
path+="$HOME/.local/bin"
if (( $+commands[aws-sso-util] )); then
  eval "$(_AWS_SSO_UTIL_COMPLETE=source_zsh aws-sso-util)"
fi

export AWS_DEFAULT_SSO_START_URL=https://d-9267707003.awsapps.com/start
export AWS_DEFAULT_SSO_REGION=us-west-2
export AWS_SDK_LOAD_CONFIG=1
export AWS_PROFILE=nonprod

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

#compdef pnpm
###-begin-pnpm-completion-###
if type compdef &>/dev/null; then
  _pnpm_completion () {
    local reply
    local si=$IFS

    IFS=$'\n' reply=($(COMP_CWORD="$((CURRENT-1))" COMP_LINE="$BUFFER" COMP_POINT="$CURSOR" SHELL=zsh pnpm completion-server -- "${words[@]}"))
    IFS=$si

    if [ "$reply" = "__tabtab_complete_files__" ]; then
      _files
    else
      _describe 'values' reply
    fi
  }
  # When called by the Zsh completion system, this will end with
  # "loadautofunc" when initially autoloaded and "shfunc" later on, otherwise,
  # the script was "eval"-ed so use "compdef" to register it with the
  # completion system
  if [[ $zsh_eval_context == *func ]]; then
    _pnpm_completion "$@"
  else
    compdef _pnpm_completion pnpm
  fi
fi
###-end-pnpm-completion-###

test -e "${HOME}/.iterm2_shell_integration.zsh" && source "${HOME}/.iterm2_shell_integration.zsh"

# Edge.js
export EDGEJS_HOME="/Users/doug.ludlow/.edgejs"
path+=("/Users/doug.ludlow/.edgejs/bin")

# Wasmer
export WASMER_DIR="/Users/doug.ludlow/.wasmer"
[ -s "$WASMER_DIR/wasmer.sh" ] && source "$WASMER_DIR/wasmer.sh"

# opencode
export PATH=/Users/doug.ludlow/.opencode/bin:$PATH
export PATH=/opt/homebrew/bin:$PATH
