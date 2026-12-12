# pinfo

A small Linux process-inspection helper for Bash and Fish. `pinfo` gathers information about one process from `/proc` and standard Linux process utilities.

It is intended as a convenient, section-based view of a process—not as a replacement for dedicated tools such as `top`, `htop`, `strace`, `lsof`, or `perf`.

## Features

- Process identity, command line, executable, working directory, and cgroup
- Memory counters and an optional `pmap` summary
- Open file descriptors, with `lsof` when available
- Network sockets, with `lsof` or `ss`
- Per-thread information
- Optional environment-variable inspection
- Matching command-line flags in Bash and Fish

## Requirements

- Linux with a mounted `/proc` filesystem
- Bash or Fish, depending on the implementation
- `ps`, `grep`, `readlink`, `tr`, and standard core utilities

Optional utilities:

| Utility | Used for |
| --- | --- |
| `lsof` | Detailed open-file and network-socket information |
| `ss` | Network-socket fallback when `lsof` is unavailable |
| `pmap` | Process memory-map summary |

Some information may be unavailable when inspecting another user's process or a process protected by system security settings. Run with appropriate privileges when necessary.

## Installation

Place the file for your shell wherever you normally keep shell functions:

- **Bash:** `pinfo.bash`
- **Fish:** `pinfo.fish` (typically `~/.config/fish/functions/`)

Load it with `source /path/to/pinfo.bash` or `source /path/to/pinfo.fish`, or restart your shell if placed in a `$PATH` inclusive location.

## Usage

The syntax is the same in both shells:

```text
pinfo [options] PID
```

Examples:

```sh
pinfo 946
pinfo --memory 946
pinfo --files 946
pinfo --network 946
pinfo --threads 946
pinfo --environment 946
pinfo --all 946
pinfo --memory --network --files 946
```

Short options are supported:

```sh
pinfo -m 946
pinfo -f -n 946
pinfo -a 946
```

### Options

| Option | Description |
| --- | --- |
| `-s`, `--summary` | Process details |
| `-m`, `--memory` | Memory counters and memory-map summary |
| `-f`, `--files` | Open file descriptors |
| `-n`, `--network` | Network connections and sockets |
| `-t`, `--threads` | Thread information |
| `-e`, `--environment` | Environment variables |
| `-a`, `--all` | All sections except environment variables |
| `-h`, `--help` | Display help |

If no section is selected, the process summary is displayed.

`--all` includes the process summary, memory, open files, network, and threads. It deliberately excludes environment variables because they frequently contain credentials and other secrets.

You can combine individual section flags. For example:

```sh
pinfo --memory --network 946
```

## Output sections

### Process

Displays the PID, parent PID, user, group, CPU and memory percentages, process state, elapsed time, start time, command, executable path, working directory, command line, and cgroup.

The executable path may include `(deleted)` if the executable was removed or replaced after the process started.

### Memory

Displays selected fields from `/proc/PID/status`, including virtual memory size, resident memory, peak resident memory, swap usage, and thread count. If `pmap` is installed, its summary is included.

### Open files

Uses `lsof` when installed. Otherwise, it lists the process's `/proc/PID/fd` entries. The fallback is less descriptive.

### Network

Uses `lsof` to list the process's network descriptors when available. Otherwise, it attempts to filter `ss -antup` output by PID. Socket visibility may depend on permissions and system configuration.

### Threads

Lists the process's threads with their thread IDs, processor, state, CPU usage, and command name.

### Environment

Prints the process environment as name/value entries. Access is subject to `/proc` permissions and Linux security settings.

**Security warning:** Environment variables can contain API keys, access tokens, passwords, database credentials, and other sensitive values. Avoid sharing or publishing this output without reviewing and redacting it.

## Permissions and limitations

- `pinfo` reads live process information. A process can exit while inspection is in progress, so some sections may be incomplete.
- Access to `/proc/PID` files is controlled by Linux permissions, mount options, and security policies such as ptrace restrictions.
- `sudo pinfo PID` will not work unless the function is defined in the root shell. Load the function in that shell first, or use the appropriate privileged shell workflow.
- The network fallback parses `ss` output and may not identify every socket in every environment. `lsof` is preferred for process-specific socket inspection.
- The reported CPU and memory percentages are point-in-time values from `ps`, not historical measurements.
- The tool does not send signals, modify processes, or change system configuration.

## License

Copyright 2026 Cordt Hanson

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the “Software”), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
