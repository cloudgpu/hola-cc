#!/usr/bin/env bash
# Library mode: a program built with --shared, loaded and driven by a C host.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/../.." && pwd)"
holacc="$root/build/holacc"
work="$(mktemp -d)"; [ -n "${KEEP:-}" ] && echo "work: $work"
server=0
trap '[ "$server" = 0 ] || kill "$server" 2>/dev/null || true; [ -n "${KEEP:-}" ] || rm -rf "$work"' EXIT
fail=0
mkdir -p "$work/build-home/.hola" "$work/run-home" "$work/project" "$work/elsewhere"

port=$(( 20000 + RANDOM % 20000 ))
python3 "$here/fake_llm.py" "$port" "$here/library.script.json" "$work/log.jsonl" &
server=$!
for _ in $(seq 50); do curl -s "http://127.0.0.1:$port/v1/models" >/dev/null 2>&1 && break; sleep 0.1; done
cat > "$work/build-home/.hola/profiles.json" <<JSON
{"default": "fake", "profiles": {"fake": {"model": "fake-model", "base_url": "http://127.0.0.1:$port/v1", "max_tokens": 1000}}}
JSON

(cd "$work" && HOME="$work/build-home" "$holacc" build "$here/library.hl" --shared -o "$work/liblibrary.so")
cc "$here/library_host.c" -L"$work" -llibrary -Wl,-rpath,"$work" -o "$work/host"

exports="$(nm -D --defined-only "$work/liblibrary.so" | awk '{print $3}' | grep -v '^hl_fn_' | grep -v '^hl_lib_' || true)"
if [ -n "$exports" ]; then echo "FAIL library: unexpected exports: $(echo $exports | head -c 300)"; fail=1; fi
if nm -D --defined-only "$work/liblibrary.so" | grep -qw main; then echo "FAIL library: exports main"; fail=1; fi

out="$(cd "$work/elsewhere" && env -i PATH="$PATH" HOME="$work/run-home" HOLA_API_KEY=k "$work/host" "$work/project" ok)"
expected="add 42
result saved the note
log yes
host still running"
if [ "$out" != "$expected" ]; then echo "FAIL library: output differs"; diff <(echo "$expected") <(echo "$out") || true; fail=1; fi
[ "$(cat "$work/project/note.txt" 2>/dev/null)" = "from the library" ] || { echo "FAIL library: note.txt not written in the root"; fail=1; }
[ ! -e "$work/elsewhere/note.txt" ] || { echo "FAIL library: wrote into the process directory"; fail=1; }

kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true; server=0
python3 "$here/fake_llm.py" "$port" "$here/library.script.json" "$work/log2.jsonl" &
server=$!
for _ in $(seq 50); do curl -s "http://127.0.0.1:$port/v1/models" >/dev/null 2>&1 && break; sleep 0.1; done
kill "$server"; wait "$server" 2>/dev/null || true; server=0
out="$(cd "$work/elsewhere" && env -i PATH="$PATH" HOME="$work/run-home" HOLA_API_KEY=k "$work/host" "$work/project" fail || echo "host exited $?")"
echo "$out" | grep -q "^error agent Worker: the model call failed" || { echo "FAIL library: no error returned for a failed model call"; echo "$out"; fail=1; }
echo "$out" | grep -q "^host still running" || { echo "FAIL library: the host did not survive a failed agent run"; echo "$out"; fail=1; }

if [ "$fail" = 0 ]; then echo "library: ok"; else exit 1; fi
