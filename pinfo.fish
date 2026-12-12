
function pinfo --description "Inspect a Linux process"
    argparse 'h/help' 's/summary' 'm/memory' 'f/files' 'n/network' 't/threads' 'e/environment' 'a/all' -- $argv
    or return 2

    if set -q _flag_help
        echo "Usage: pinfo [options] PID"
        echo ""
        echo "Options:"
        echo "  -s, --summary       Process details (default)"
        echo "  -m, --memory        Memory usage and mappings"
        echo "  -f, --files         Open file descriptors"
        echo "  -n, --network       Network connections"
        echo "  -t, --threads       Thread information"
        echo "  -e, --environment   Environment variables (may contain secrets)"
        echo "  -a, --all           All sections except environment"
        echo "  -h, --help          Show this help"
        return 0
    end

    if test (count $argv) -ne 1
        echo "Usage: pinfo [options] PID" >&2
        return 2
    end

    set -l pid $argv[1]

    if not string match -rq '^[0-9]+$' -- $pid
        echo "Invalid PID: $pid" >&2
        return 2
    end

    if not test -d /proc/$pid
        echo "Process $pid does not exist." >&2
        return 1
    end

    set -l selected false
    for flag in _flag_summary _flag_memory _flag_files _flag_network _flag_threads _flag_environment _flag_all
        if set -q $flag
            set selected true
        end
    end

    set -l summary false
    if not $selected; or set -q _flag_summary; or set -q _flag_all
        set summary true
    end

    if $summary
        echo ""
        echo "=== PROCESS ==="
        ps -p $pid -o pid,ppid,user,group,%cpu,%mem,stat,etime,lstart,cmd
        echo "Executable: "(readlink /proc/$pid/exe)
        echo "Working directory: "(readlink /proc/$pid/cwd)
        echo "Command line:"
        string split0 < /proc/$pid/cmdline
        echo "Cgroup:"
        cat /proc/$pid/cgroup
    end

    if set -q _flag_memory; or set -q _flag_all
        echo ""
        echo "=== MEMORY ==="
        grep -E '^(VmPeak|VmSize|VmRSS|VmHWM|VmData|VmStk|VmExe|VmLib|VmSwap|Threads):' /proc/$pid/status
        if type -q pmap
            echo ""
            pmap -x $pid | tail -n 5
        end
    end

    if set -q _flag_files; or set -q _flag_all
        echo ""
        echo "=== OPEN FILES ==="
        if type -q lsof
            lsof -nP -p $pid
        else
            ls -l /proc/$pid/fd
        end
    end

    if set -q _flag_network; or set -q _flag_all
        echo ""
        echo "=== NETWORK ==="
        if type -q lsof
            lsof -nP -a -p $pid -i
        else if type -q ss
            ss -antup | string match -r "pid=$pid,"
        else
            echo "Neither lsof nor ss is installed."
        end
    end

    if set -q _flag_threads; or set -q _flag_all
        echo ""
        echo "=== THREADS ==="
        ps -L -p $pid -o pid,tid,psr,stat,%cpu,comm
    end

    if set -q _flag_environment
        echo ""
        echo "=== ENVIRONMENT ==="
        string split0 < /proc/$pid/environ
    end
end
