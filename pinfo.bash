
pinfo() {
    local usage="Usage: pinfo [options] PID

Options:
  -s, --summary       Process details (default)
  -m, --memory        Memory usage and mappings
  -f, --files         Open file descriptors
  -n, --network       Network connections
  -t, --threads       Thread information
  -e, --environment   Environment variables (may contain secrets)
  -a, --all           All sections except environment
  -h, --help          Show this help"

    local summary=0 memory=0 files=0 network=0 threads=0 environment=0 all=0
    local pid

    while (($#)); do
        case "$1" in
            -s|--summary) summary=1 ;;
            -m|--memory) memory=1 ;;
            -f|--files) files=1 ;;
            -n|--network) network=1 ;;
            -t|--threads) threads=1 ;;
            -e|--environment) environment=1 ;;
            -a|--all) all=1 ;;
            -h|--help) printf '%s\n' "$usage"; return 0 ;;
            --) shift; break ;;
            -*) printf 'Unknown option: %s\n%s\n' "$1" "$usage" >&2; return 2 ;;
            *)
                if [[ -n "$pid" ]]; then
                    printf 'Only one PID may be specified.\n' >&2
                    return 2
                fi
                pid=$1
                ;;
        esac
        shift
    done

    if [[ -n "$1" ]]; then
        if [[ -n "$pid" ]]; then
            printf 'Only one PID may be specified.\n' >&2
            return 2
        fi
        pid=$1
        shift
    fi

    if (($#)) || [[ ! "$pid" =~ ^[0-9]+$ ]]; then
        printf '%s\n' "$usage" >&2
        return 2
    fi

    if [[ ! -d "/proc/$pid" ]]; then
        printf 'Process %s does not exist.\n' "$pid" >&2
        return 1
    fi

    if ((!summary && !memory && !files && !network && !threads && !environment && !all)); then
        summary=1
    fi

    if ((all)); then
        summary=1 memory=1 files=1 network=1 threads=1
    fi

    _pinfo_section() {
        printf '\n=== %s ===\n' "$1"
    }

    if ((summary)); then
        _pinfo_section "PROCESS"
        ps -p "$pid" -o pid,ppid,user,group,%cpu,%mem,stat,etime,lstart,cmd
        printf 'Executable: %s\n' "$(readlink "/proc/$pid/exe")"
        printf 'Working directory: %s\n' "$(readlink "/proc/$pid/cwd")"
        printf 'Command line:\n'
        tr '\0' ' ' < "/proc/$pid/cmdline"
        printf '\nCgroup:\n'
        cat "/proc/$pid/cgroup"
    fi

    if ((memory)); then
        _pinfo_section "MEMORY"
        grep -E '^(VmPeak|VmSize|VmRSS|VmHWM|VmData|VmStk|VmExe|VmLib|VmSwap|Threads):' "/proc/$pid/status"
        if command -v pmap >/dev/null 2>&1; then
            printf '\n'
            pmap -x "$pid" | tail -n 5
        fi
    fi

    if ((files)); then
        _pinfo_section "OPEN FILES"
        if command -v lsof >/dev/null 2>&1; then
            lsof -nP -p "$pid"
        else
            ls -l "/proc/$pid/fd"
        fi
    fi

    if ((network)); then
        _pinfo_section "NETWORK"
        if command -v lsof >/dev/null 2>&1; then
            lsof -nP -a -p "$pid" -i
        elif command -v ss >/dev/null 2>&1; then
            ss -antup | grep -F "pid=$pid," || true
        else
            printf 'Neither lsof nor ss is installed.\n'
        fi
    fi

    if ((threads)); then
        _pinfo_section "THREADS"
        ps -L -p "$pid" -o pid,tid,psr,stat,%cpu,comm
    fi

    if ((environment)); then
        _pinfo_section "ENVIRONMENT"
        tr '\0' '\n' < "/proc/$pid/environ"
    fi
}
