# please — Polite Sudo Wrapper

> Re-run your last command with `sudo` **only if** it failed for permission, after a 1-second cooldown and a tiny ASCII bow: `🙏`

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](#license) [![Shell](https://img.shields.io/badge/shell-bash-black)](#requirements) [![Lines](https://img.shields.io/badge/≈-50%20lines-lightgrey)]()

---

## Why?

You fat-finger `sudo` and retype the whole line. **please** watches the exit of your last command; if it failed with a permission error, it politely retries with `sudo`—after a quick 1s pause so you can cancel—then prints a tiny `🙏`.

---

## Features

* 🔁 Auto-retry previous command with `sudo` on permission errors
* ⏱️ 1-second cooldown (press `Ctrl+C` to abort)
* 🙏 Minimal, friendly feedback
* 🧩 Drop-in shell function or tiny script (≈50 lines)
* 📚 Optional teach-mode: shows helpful `sudo` tips via `tldr sudo`
* 🧪 No re-exec on success or non-permission failures
* 🛡️ No telemetry, no aliases hijacked

---

## Requirements

* Bash 4+ (works in Zsh/Fish when sourced via bash function or wrapper)
* `sudo` installed
* (Optional) [`tldr`](https://tldr.sh/) for teach-mode tips

---

## Install

### One-liner (user)

```bash
curl -fsSL https://raw.githubusercontent.com/makalin/please/main/please.sh -o ~/.local/bin/please \
  && chmod +x ~/.local/bin/please \
  && echo 'source ~/.local/bin/please' >> ~/.bashrc
```

### System-wide (root)

```bash
install -Dm755 please.sh /usr/local/bin/please
# For shell integration:
echo 'source /usr/local/bin/please' >/etc/profile.d/please.sh
```

> **Note:** `please` is a shell function + small helper. Sourcing enables “retry previous command” behavior seamlessly.

---

## Quick Start

Add to your `~/.bashrc` (or source the installed file):

```bash
# --- please (core) ---
please() {
  local code=$1; shift || true
  if [[ $code -ne 0 && -n "${PLEASE_LAST_CMD:-}" && "${PLEASE_REASON:-}" == "perm" ]]; then
    echo "please: retrying with sudo in 1s… (Ctrl+C to cancel)  🙏"
    sleep 1
    sudo bash -lc "${PLEASE_LAST_CMD}"
    return
  fi
}

# Trap to remember last command + reason
trap '__please_trap "${BASH_COMMAND}" "$?"' DEBUG

__please_trap() {
  local cmd="$1" rc="$2"
  PLEASE_LAST_CMD="$cmd"
  if [[ $rc -ne 0 && "$(__please_is_perm_error "$rc" "$cmd")" == "yes" ]]; then
    PLEASE_REASON="perm"
  else
    PLEASE_REASON=""
  fi
}

__please_is_perm_error() {
  local rc="$1" cmd="$2"
  # Heuristics: exit codes & common stderr phrases captured via PIPESTATUS and last output (optional)
  # Minimal default: if rc==126/13 or command starts with `./` lacking exec bit, assume permission.
  [[ "$rc" -eq 126 ]] && echo yes && return
  [[ "$rc" -eq 13 ]] && echo yes && return
  # Extend with pattern checks via PLEASE_LAST_STDERR if you capture it.
  echo no
}
# --- end please ---
```

Open a new shell or `source ~/.bashrc`.

---

## Usage

Just run commands as usual:

```bash
mkdir /etc/foo
# -> permission denied
# please auto-detects and after 1s re-runs:
# sudo mkdir /etc/foo   🙏
```

Manual invoke (optional):

```bash
please $?
```

Teach-mode (optional tips after a sudo retry):

```bash
export PLEASE_TEACH=1
# when a retry happens, prints a short `tldr sudo` excerpt.
```

---

## How It Works

1. A DEBUG trap records the last command and exit code.
2. If the exit suggests a permission problem (`126`, `EACCES`, exec bit missing, etc.), `please` arms itself.
3. On the next prompt (or when run as `please $?`), it sleeps 1s, then executes `sudo bash -lc "<last cmd>"`.
4. If `PLEASE_TEACH=1` and `tldr` is present, it prints a couple of `sudo` tips (e.g., `-k`, `-S`, `-v`, `-n`).

---

## Configuration

```bash
export PLEASE_COOLDOWN=1     # seconds (default 1)
export PLEASE_TEACH=1        # enable tldr hints
export PLEASE_LOG=~/.please  # optional log file of retries
```

---

## Compatibility

* Bash primary.
* Zsh: `emulate bash` or source via `bash -lc` wrapper.
* Fish: use a tiny shim that launches bash to manage the trap.

---

## Caveats

* Not all permission failures are detectable without parsing stderr. You can capture stderr into `PLEASE_LAST_STDERR` for stricter heuristics if desired.
* Commands with complex quoting may need `bash -lc` (already used).
* Does not re-run pipelines piecewise; it replays the full line.
* Use responsibly on systems with strict `sudo` policies.

---

## Examples

```bash
# chmod needs root
chmod +x /usr/local/bin/tool
# -> permission denied → please → sudo chmod +x …  🙏

# writing to root files
echo 1 >/proc/sys/net/ipv4/ip_forward
# -> permission denied → sudo bash -lc 'echo 1 > /proc/sys/net/ipv4/ip_forward'  🙏
```

---

## Uninstall

Remove sourced lines from your shell rc and delete the file:

```bash
sed -i.bak '/source .*please/d' ~/.bashrc
rm -f ~/.local/bin/please
```

---

## Roadmap

* Better stderr heuristics for diverse locales
* Per-command allow/deny list
* Fish/Zsh native implementations
* NOPASSWD awareness / sudo-askpass UX

---

## Contributing

PRs welcome! Keep it tiny, readable, and POSIX-lean where possible. Add tests and a short demo gif.

---

## License

MIT © Mehmet T. AKALIN.
