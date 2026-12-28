# tarx-helpers

Tar helpers for small, local archives. The entry point is `bin/tarx`; defaults live in `config/tarx.toml`. The implementation uses bash, coreutils, and tar only.

## Quick start

```sh
bin/tarx create backup.tar.gz src config
bin/tarx list backup.tar.gz
bin/tarx extract backup.tar.gz /tmp/restore
```

## Commands

| Command | Arguments | Purpose |
| --- | --- | --- |
| `create` | `ARCHIVE PATH...` | Create a gzipped archive from safe relative paths. |
| `extract` | `ARCHIVE DEST` | Validate members, then extract into `DEST`. |
| `list` | `ARCHIVE` | Print archive members. |

## Options

| Flag | Default | Meaning |
| --- | --- | --- |
| `--config PATH` | `config/tarx.toml` | Read defaults from an alternate TOML file. |
| `-h`, `--help` | | Print usage and exit 0. |

## Configuration

The file contains one `[tarx]` table. Values are read as strings.

| Key | Default | Notes |
| --- | --- | --- |
| `create_flags` | `-czf` | Flags passed to `tar` for `create`. |
| `extract_flags` | `-xzf` | Flags passed to `tar` for `extract`. |
| `max_members` | `10000` | Reject archives with more members than this. |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Command completed. |
| `1` | Tar failure or rejected path/member limit. |
| `2` | Usage error. |

## Sample session

```console
$ mkdir -p demo/src
$ echo alpha > demo/src/a.txt
$ bin/tarx create demo/out.tar.gz demo/src
$ bin/tarx list demo/out.tar.gz
demo/src/
demo/src/a.txt
$ bin/tarx extract demo/out.tar.gz demo/restore
$ cat demo/restore/demo/src/a.txt
alpha
```

## Safety notes

- Absolute paths, `..` components, repeated slashes, and empty members are rejected before extraction.
- The member limit is counted from `tar -tf` output before extraction writes any file.
- Existing destination files are overwritten by tar's default behavior; use a clean directory when testing.

## Tests

```sh
make test
make lint
```

## Project layout

```text
bin/tarx            entry point
lib/tarx_common.sh  shared helpers
config/tarx.toml    defaults
tests/test_tarx.sh  shell tests
```
