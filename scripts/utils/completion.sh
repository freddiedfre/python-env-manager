#!/usr/bin/env bash

# PEM Shell Completion
# Source this file in your .bashrc or .zshrc

_pem_completions() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    opts="init list scan doctor backup stats setup --help --version"

    case "${prev}" in
        init)
            # Suggest templates
            local templates="standard web data-science devops jupyter"
            COMPREPLY=( $(compgen -W "${templates}" -- ${cur}) )
            return 0
            ;;
        *)
            ;;
    esac

    COMPREPLY=( $(compgen -W "${opts}" -- ${cur}) )
    return 0
}

complete -F _pem_completions pem
