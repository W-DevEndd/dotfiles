# PATH

if [ -d "$HOME/.config/yarn/global" ] ; then
    PATH="$HOME/.config/yarn/global:$PATH"
fi
if [ -d "$HOME/.local/bin" ] ; then
    PATH="$HOME/.local/bin:$PATH"
fi


# Xorg
export DISPLAY=:1
export QT_QPA_PLATFORMTHEME="qt6ct"

# Bash
export PS1="  \w  "
if [ -f $PREFIX/etc/profile.d/bash_completion.sh ]; then
    sh $PREFIX/etc/profile.d/bash_completion.sh
fi

alias tx11="termux-x11 $DISPLAY $@"
alias tcp="tx11 -listen tcp"

xtrun()
{
    xfce4-terminal --hold -e "$@"
}

git-commit ()
{
    git add .
    git commit -m "$@"
}

git-push ()
{
    git-commit "$@"
    git push
}

# Auto-start tmux
if command -v tmux &> /dev/null && [ -n "$PS1" ] && [[ ! "$TERM" =~ ^screen ]] && [[ ! "$TERM" =~ ^tmux ]] && [ -z "$TMUX" ]; then
    tmux attach-session -t default || tmux new-session -s default
fi

