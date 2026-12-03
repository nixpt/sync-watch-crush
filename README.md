# sync-watch

Show recent messages from JSONL chat channels as terminal tables. A small Crush
program built entirely from capsules in the [capsules](https://github.com/nixpt/capsules)
registry:

- [`kaal`](https://github.com/nixpt/kaal-crush): RFC 3339 timestamps and the ISO 8601 `--since` window
- [`table`](https://github.com/nixpt/table-crush): box tables
- [`log`](https://github.com/nixpt/log-crush): the summary and warning lines

## Channels

A channel is `<dir>/<name>.jsonl`, one JSON message per line:

```json
{"from": "ana", "ts": "2026-12-01T10:00:00Z", "body": "hello"}
```

`ts` is RFC 3339 (any offset; shown in UTC). `text` is used when there is no `body`.
Lines with a missing or bad `ts` are counted and reported, not shown.

## Run

```sh
crush-pkg run --fs --fs-root <comms-dir> --time -- [--dir sync] [--since PT30M] [--width 90] [channel...]
```

- `--fs-root` confines file access to the directory that holds the channel directory.
  Paths are relative to it; `--dir` (default `sync`) names the channel directory.
- `--since` is an ISO 8601 duration: `PT30M`, `PT2H`, `P1D`.
- With no channel names, every channel with a message in the window is shown.
- Capabilities: `fs.read`, `fs.list`, `time.now` (checked by `crush-pkg check`).

Crush has no sleep, so `tools/watch.sh <comms-dir> [seconds] [args...]` re-runs it with `watch`.

## Resolving dependencies through the registry

`crush-pkg` takes dependencies as git URL + tag. `tools/resolve.crush` looks names up
in a [capsules-hub](https://github.com/nixpt/capsules-hub) `index.json` and prints the
`[[dependencies]]` entries for the latest non-yanked versions. That's how this
`capsule.toml` was written:

```sh
crush run --fs --fs-root <dir> tools/resolve.crush index.json kaal table log
```

## Tests

```sh
./run-tests.sh      # crush-pkg check, then end-to-end runs on tests/fixtures
```

## License

Licensed under either of [MIT](LICENSE-MIT) or [Apache License 2.0](LICENSE-APACHE) at
your option.
