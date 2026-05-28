# shellfn-profile

Small bash helpers for creating directories, moving around the tree, and
checking file sizes before a webhook payload is sent. The functions are
plain bash and read their limits from a small JSON file.

## Quick start

```sh
git clone https://github.com/eemzmme/shellfn-profile.git ~/.shellfn
printf '\n. ~/.shellfn/.bashrc\n' >> ~/.bashrc
exec "$SHELL"
```

Then:

```sh
mkd reports/2024
fsize_h payload.json
payload_guard payload.json
```

## Functions

| Function | Arguments | Behaviour |
| --- | --- | --- |
| `mkd` | `dir...` | Creates each directory with `mkdir -p`, then enters the first one. |
| `cdd` | `[dir]` | Enters `dir`, or the configured fallback when the path is missing. |
| `fsize` | `file` | Prints the byte count of a regular file. |
| `fsize_h` | `file` | Prints a human readable size such as `4.0KB`. |
| `check_limit` | `file [limit]` | Fails when the file is larger than `limit` bytes. |
| `payload_size` | `payload.json` | Prints the size of the compacted JSON document. |
| `payload_guard` | `payload.json` | Fails when the payload exceeds `max_payload_bytes`. |

## Configuration

`config/functions.json` is read on demand; every key has a fallback in
`lib/config.sh`, so a missing or broken file never blocks the shell.

| Key | Default | Meaning |
| --- | --- | --- |
| `max_payload_bytes` | `8192` | Hard limit used by `payload_guard`. |
| `size_warn_bytes` | `65536` | Default threshold for `check_limit`. |
| `cdd_fallback` | `home` | Where `cdd` goes when the target is absent. |

Environment:

- `SHELLFN_ROOT` - checkout location, defaults to `$HOME/.shellfn`.
- `SHELLFN_CONFIG` - override for the JSON config path.

## Sample session

```console
$ mkd tmp/hooks
$ printf '{"id": 7, "event": "push"}' > tmp/hooks/payload.json
$ payload_guard tmp/hooks/payload.json
23
$ check_limit tmp/hooks/payload.json 20
check_limit: tmp/hooks/payload.json is 23 bytes (limit 20)
$ echo $?
1
```

## Tests

```sh
bash tests/run_tests.sh
```

The harness builds throwaway directories under `mktemp -d`, sources both
library files, and exits non-zero when any check fails. Exit codes used by
the helpers: `0` success, `1` rejected input, `2` missing or invalid argument.
