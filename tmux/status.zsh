# Báo cho tab tmux biết lệnh nào đang chạy và khi nào xong. Được source từ ~/.zshrc.
[[ -n $TMUX_PANE && -z $NVIM ]] || return 0
zmodload zsh/datetime
autoload -Uz add-zsh-hook

# Agent: biết đang làm hay đang nghỉ (Claude, Codex, agy báo chính xác qua hook).
typeset -ga TMUX_ST_AGENTS=(claude codex agy aider kiro-cli muse pi hermes gemini opencode grok)
# Chương trình tương tác: chỉ hiện tên, không tính là "đang chạy / xong".
typeset -ga TMUX_ST_APPS=(nvim vim vi less more man htop btop top ssh lazygit tig fzf tmux watch sqlite3 psql mysql python python3 ipython node)
# Lệnh ngắn hơn số giây này thì không báo xong.
typeset -g TMUX_ST_MIN=5

# Codex chạy qua server nền thì hook không biết mình thuộc pane nào, nên trong tmux chạy riêng từng pane.
codex() {
    case $1 in
        ''|-*|resume|fork) command codex --no-daemon "$@" ;;
        *) command codex "$@" ;;
    esac
}

_tmux_st_preexec() {
    local -a w=(${(z)2}); local cmd st=run
    # Bỏ qua phần đầu: `cd x &&`, sudo, env, VAR=...
    while (( $#w > 1 )); do
        case $w[1] in
            cd|source|.) (( ${w[(I)&&]} || ${w[(I);]} )) || break
                while (( $#w > 1 )) && [[ $w[1] != '&&' && $w[1] != ';' ]]; do shift w; done; shift w ;;
            sudo|env|time|nohup|exec|command|noglob|*=*|-*) shift w ;;
            *) break ;;
        esac
    done
    cmd=${${(Q)w[1]}:t}; cmd=${cmd//[^A-Za-z0-9._+-]/}
    if (( ${TMUX_ST_AGENTS[(Ie)$cmd]} )); then
        # Có hook thì chờ hook báo. Codex vẫn đoán tới khi hook chạy, vì hook có thể chưa được duyệt.
        st=agent
        [[ $cmd == claude ]] && st=idle
        [[ $cmd == agy ]] && grep -qs tmux/agent-state ~/.gemini/config/hooks.json && st=idle
    elif (( ${TMUX_ST_APPS[(Ie)$cmd]} )); then
        # `python x.py` là việc cần chờ, `python` không tham số thì không.
        [[ $cmd == (python|python3|node) && $#w -gt 1 ]] || st=app
    fi
    _tmux_st=$st _tmux_t=$EPOCHSECONDS
    tmux set -p -t $TMUX_PANE @cmd "${cmd[1,16]}" \; set -p -t $TMUX_PANE @t $_tmux_t \; set -p -t $TMUX_PANE @st $st 2>/dev/null
}

_tmux_st_precmd() {
    local rc=$? st= d txt
    [[ -n $_tmux_st ]] || return 0
    if [[ $_tmux_st == run ]] && (( (d = EPOCHSECONDS - _tmux_t) >= TMUX_ST_MIN )); then
        (( rc == 0 )) && st=ok || st=fail
        (( rc == 130 )) && st=   # tự nhấn Ctrl-C
        (( d < 60 )) && txt=${d}s || { (( d < 3600 )) && txt=$((d/60))m || txt=$((d/3600))h$((d%3600/60))m; }
    fi
    _tmux_st=
    if [[ -n $st ]]; then
        tmux set -p -t $TMUX_PANE @dur $txt \; set -p -t $TMUX_PANE @st $st 2>/dev/null
    else
        tmux set -pu -t $TMUX_PANE @st 2>/dev/null
    fi
}

add-zsh-hook preexec _tmux_st_preexec
# Đứng đầu danh sách để đọc đúng mã thoát của lệnh vừa chạy.
precmd_functions=(_tmux_st_precmd ${precmd_functions:#_tmux_st_precmd})
