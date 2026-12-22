#! bash oh-my-bash.module
# amoled: monochrome prompt matching the amoled-i3 rice (see config/quickshell/Theme.qml).
#
#   09:41  user@host  amoled-i3  main ✗  ›
#
# Grey for context, white for where you are, red only when something needs attention:
# a dirty git tree, or a non-zero exit status on the arrow.

_amoled_c() { printf '\[\e[%s38;2;%sm\]' "$1" "$2"; }
_amoled_text=$(_amoled_c '' '255;255;255')    # Theme.text   #ffffff
_amoled_bold=$(_amoled_c '1;' '255;255;255')
_amoled_dim=$(_amoled_c '' '122;122;122')     # Theme.dim    #7a7a7a
_amoled_faint=$(_amoled_c '' '64;64;64')
_amoled_urgent=$(_amoled_c '1;' '255;77;77')  # Theme.urgent #ff4d4d
_amoled_reset='\[\e[0m\]'

SCM_NONE_CHAR=''
SCM_GIT_CHAR=''
SCM_THEME_PROMPT_PREFIX="${_amoled_dim} "
SCM_THEME_PROMPT_SUFFIX=''
SCM_THEME_PROMPT_DIRTY=" ${_amoled_urgent}✗"
SCM_THEME_PROMPT_CLEAN=''
SCM_GIT_SHOW_MINIMAL_INFO=true

THEME_SHOW_CLOCK=${THEME_SHOW_CLOCK:-true}
THEME_CLOCK_FORMAT=${THEME_CLOCK_FORMAT:-%H:%M}

OMB_PROMPT_VIRTUALENV_FORMAT='(%s) '
OMB_PROMPT_CONDAENV_FORMAT='(%s) '
OMB_PROMPT_SHOW_PYTHON_VENV=${OMB_PROMPT_SHOW_PYTHON_VENV:=true}

function _omb_theme_PROMPT_COMMAND() {
    local rc=$?
    local python_venv; _omb_prompt_get_python_venv
    local clock=''
    [[ $THEME_SHOW_CLOCK == true ]] && clock="${_amoled_faint}$(date +"$THEME_CLOCK_FORMAT") "
    local arrow=$_amoled_text
    ((rc != 0)) && arrow=$_amoled_urgent

    history -a
    PS1="${clock}${_amoled_dim}${python_venv}\u@\h ${_amoled_bold}\W$(scm_prompt_info) ${arrow}›${_amoled_reset} "
}

_omb_util_add_prompt_command _omb_theme_PROMPT_COMMAND
