# Fedora-Pop CLI Bash Completion
# Source this in your ~/.bashrc for command completion

_fedora_pop_completion() {
    local cur prev words cword
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    
    local commands="status benchmark security-check optimize monitor profile cloud-deploy update-check hardware-info dev-env snapshot recovery tuning test-system help"
    
    case "$prev" in
        fedora-pop)
            COMPREPLY=( $(compgen -W "$commands" -- "$cur") )
            ;;
        status|benchmark|security-check|optimize|monitor|profile|help)
            COMPREPLY=()
            ;;
        *)
            COMPREPLY=()
            ;;
    esac
    
    return 0
}

complete -F _fedora_pop_completion fedora-pop

# Fedora-Pop Aliases and Functions

# System status shortcut
alias fp-status='fedora-pop status'

# Benchmark shortcut
alias fp-bench='fedora-pop benchmark'

# Security check
alias fp-sec='fedora-pop security-check'

# Hardware info
alias fp-hw='fedora-pop hardware-info'

# System monitor
alias fp-mon='fedora-pop monitor'

# Quick update check
alias fp-upd='fedora-pop update-check'

# Development environment
alias fp-dev='fedora-pop dev-env'

# Snapshot management
alias fp-snap='fedora-pop snapshot'

# System recovery
alias fp-recover='fedora-pop recovery'

# Testing
alias fp-test='fedora-pop test-system'

# Tuning profiles
alias fp-tune='fedora-pop tuning'

# Function: Quick system diagnosis
fp-diagnose() {
    echo "System Diagnosis Report"
    echo "======================="
    echo
    fedora-pop status
    echo
    echo "Security Status:"
    fedora-pop security-check
    echo
    echo "Available Updates:"
    fedora-pop update-check
}

# Function: Quick performance check
fp-quick-bench() {
    echo "Quick Performance Check"
    echo "======================="
    fp-benchmark quick
}

# Function: Create and activate dev environment
fp-new-project() {
    local project_name="${1:-.}"
    local project_type="${2:-python}"
    
    if [[ "$project_name" == "." ]]; then
        project_name=$(basename "$(pwd)")
    fi
    
    echo "Creating project: $project_name ($project_type)"
    fedora-pop dev-env create --name "$project_name" --type "$project_type"
    
    if [[ -f ".devenv/projects/$project_name/activate.sh" ]]; then
        source ".devenv/projects/$project_name/activate.sh"
    fi
}

# Function: Safe snapshot before major changes
fp-snapshot-before() {
    local tag="${1:-manual-$(date +%s)}"
    echo "Creating snapshot with tag: $tag"
    sudo fedora-pop snapshot create --tag "$tag" --desc "Manual snapshot before changes"
}

# Function: List recent snapshots
fp-snapshots() {
    fedora-pop snapshot list | tail -10
}

# Function: Profile a command
fp-profile-cmd() {
    local cmd="$1"
    shift
    echo "Profiling: $cmd"
    fedora-pop profile "$cmd" "$@"
}

# Function: Run all tests
fp-full-test() {
    echo "Running complete system test suite..."
    fedora-pop test-system full "$@"
}
