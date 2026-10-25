#
# ~/.bash_profile
#

case ":${PATH}:" in
    *":${HOME}/.local/bin:"*) ;;
    *) export PATH="${PATH}:${HOME}/.local/bin" ;;
esac

export EDITOR="emacsclient --alternate-editor= -c"
export VISUAL=$EDITOR

if [ -f "$HOME/.bashrc" ]; then
    source "$HOME/.bashrc"
fi
