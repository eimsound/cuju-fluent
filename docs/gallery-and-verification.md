# Gallery and verification

This guide covers running the interactive `examples/fluent_gallery` application, executing the repository verification script (`scripts/verify.sh`), checking formal proofs on the pure theming core, and understanding the CI workflows.

## Interactive Fluent gallery

`examples/fluent_gallery/` is a pure-Clever desktop application with no Rust boilerplate and no hand-written FFI exports. Its `src/model/registry*.clvr` files register 67 pages across 15 navigation groups:

- Overview, Basic input, Text, Collections, Navigation, Status and information, Dialogs and flyouts, Media, icons and paths, Layout, Styling and themes, Motion, Windows, Desktop integration, Accessibility, and Settings (pinned footer).

The gallery shell renders a 48px custom title bar (`fluentTitleBarShell`) with back history, pane toggle, and live search filtering across page titles and keywords. Inside the Settings page (and appearance controls), you can switch Light, Dark, High Contrast, and System modes, choose among 6 accent options (`System`, `Blue`, `Emerald`, `Crimson`, `Violet`, `Orange`), toggle compact density and RTL layout, change scrollbar visibility, adjust motion settings, and zoom with `Ctrl+=`, `Ctrl+-`, and `Ctrl+0`.

Run the gallery from `examples/fluent_gallery/`:

```bash
cd examples/fluent_gallery

# Run stepFast == stepNaive parity and state encode/decode roundtrip tests
cuju test --parity

# Launch the interactive desktop window (pass --headless --frames 3 --perf-hud for headless rendering)
cuju dev

# Build the application shared library (dist/libcuju_app.so)
cuju build
```

The pure-Clever gallery smoke suite lives in `examples/fluent_gallery/src/smoke/gallery_smoke.clvr`, which `src/main.clvr` never imports so normal app builds skip it. Run it directly with `clever`:

```bash
cd examples/fluent_gallery
clever run src/smoke/gallery_smoke.clvr gallerySmoke
```

## Verification script (`scripts/verify.sh`)

`scripts/verify.sh` is the main repository gate. Run it with no arguments to execute every core step in order, pass specific step names to narrow a run, or pass `--list` to inspect available steps:

```bash
scripts/verify.sh --list
scripts/verify.sh prereqs fmt
scripts/verify.sh check
scripts/verify.sh smoke
```

### Core steps

| Step | What it checks |
| --- | --- |
| `prereqs` | Verifies required CLI tools (`timeout`, `xargs`, `cmp`, `realpath`, `mktemp`, `python3`, `sed`, `grep`), checks that `./clever-toolchain` and `examples/fluent_gallery/clever-toolchain` match `0.4.2`, validates the resolved `clever` binary version, and confirms `../cuju/clever.toml` and `../cuju-icons-fluent/clever.toml` exist |
| `fmt` | Runs `clever fmt --check` on every tracked `.clvr` file under `src`, `tests`, and `examples` |
| `check` | Runs bounded-parallel `clever check` on every `.clvr` file under `src`, `tests`, and `examples/fluent_gallery/src` |
| `smoke` | Fails closed if any `tests/*.clvr` file (40 files), any non-private `fun ...Smoke...(` in `tests/`, or any `test "..."` block in a test-only file (a file with no mapped `run` entry; 5 of the 15 `test` blocks across `tests/` are registered individually while 10 live in 3 mixed files that have mapped `run` entries) is missing from `SMOKES`, then runs all 67 entries (51 `run` and 5 `test` entries from `tests/` plus 11 aggregate `src/` module smokes) |

`scripts/verify.sh` intentionally excludes `examples/fluent_gallery/src/smoke/gallery_smoke.clvr` from the `smoke` step because of CI memory and runtime budgets. The `fmt` and `check` steps still cover all gallery sources.

### Environment variables

| Variable | Allowed range / type | Default | Purpose |
| --- | --- | --- | --- |
| `CUJU_FLUENT_VERIFY_JOBS` | Integer `1..64` | `min(nproc, 4)` | Parallel `clever check` workers |
| `CUJU_FLUENT_SMOKE_JOBS` | Integer `1..16` | `2` | Parallel smoke workers |
| `CUJU_FLUENT_SMOKE_TIMEOUT` | Integer `1..86400` (seconds) | `600` | Per-smoke execution timeout |
| `CUJU_FLUENT_TIMEOUT_<STEP>` | Integer `1..86400` (seconds) | `600` (`fmt`), `900` (`check`) | Per-command timeout for a step (for example `CUJU_FLUENT_TIMEOUT_CHECK`) |
| `CUJU_FLUENT_VERIFY_LOG_DIR` | Directory path | Temporary directory under `TMPDIR` (deleted on success) | Preserves logs in a fresh `verify-run.XXXXXX` subdirectory without touching existing files |
| `CLEVER` | Command name or executable path | `clever` on `PATH` | Overrides the `clever` executable; toolchain shims are unwrapped automatically and verified against `clever-toolchain` |

`scripts/verify.sh` unsets `CLEVER_TOOLCHAIN`, `CLEVER_TOOLCHAIN_VERSION`, and `CLEVER_STD` so the version pinned in `./clever-toolchain` always governs the run.

## Formal proofs and runtime checks

`src/theming/pure.clvr` carries `@noabort` guarantees and 23 machine-checked `law` proofs. Verify zero trap sites, inspect the native trust report, discharge all proofs, and run the release gate under Clever 0.4.2 with:

```bash
clever checks src/theming/pure.clvr --input
clever trust src/theming/pure.clvr
clever prove src/theming/pure.clvr -o /tmp/pure.proofs.json
clever gate src/theming/pure.clvr --wasm-route direct --allow wasm-imports,wasm-unreachable -o /tmp/pure.gate.json
```

On Clever 0.4.2, the direct WebAssembly route emits host-runtime imports and 3 `unreachable` instructions not known to be dead in `isValidFluentConfigMode`, `normalizeFluentConfigMode`, and `pureThemeSmoke`, so `clever gate` requires `--allow wasm-imports,wasm-unreachable` (producing `gate: pass-relaxed` while keeping `noabort`, `prove`, `axioms`, `c-traps`, `c-heap`, `unsafe`, `sorry`, and `axiom` strict).

## CI workflows

Two GitHub Actions workflows run in this repository:

- **`.github/workflows/ci.yml`** runs on pushes to `main`, pull requests, and `workflow_dispatch` on `ubuntu-24.04`. It checks out `cuju-fluent` alongside sibling `cuju` and `cuju-icons-fluent`, installs the checksum-pinned Clever toolchain with `scripts/install-clever.sh`, sets `CUJU_FLUENT_VERIFY_JOBS=2` and `CUJU_FLUENT_SMOKE_JOBS=2`, and runs `prereqs`, `fmt`, `check`, and `smoke`.
- **`.github/workflows/docs.yml`** triggers on changes to `docs/**`, `scripts/build-docs.sh`, `.github/workflows/docs.yml`, or `workflow_dispatch`. On pull requests, the `build` job installs `uv` and runs `bash scripts/build-docs.sh` with read-only permissions. On pushes to `main` or manual dispatches, the `deploy` job builds the bilingual site and deploys `site/` to GitHub Pages.

## Building these docs locally

Install `uv` and invoke `scripts/build-docs.sh` by its path from any working directory. From the repository root:

```bash
bash scripts/build-docs.sh
```

From `docs/`, invoke `bash ../scripts/build-docs.sh` instead.

The script builds English into `site/` and Simplified Chinese into `site/zh/` using `docs/pyproject.toml` (`zensical==0.1.6`), `docs/zensical.toml`, and `docs/zensical.zh.toml` with `--clean --strict`.

## Troubleshooting

- **Missing sibling manifest error.** `verify: missing sibling package manifest '../cuju/clever.toml'` means `cuju` or `cuju-icons-fluent` is not checked out beside `cuju-fluent`. Place all three directories under the same parent folder.
- **Toolchain version mismatch.** `clever-toolchain pins 0.4.2` indicates the `clever` binary on `PATH` does not match `0.4.2`. Install the pinned archive with `scripts/install-clever.sh` or set `CLEVER=/path/to/clever-0.4.2/bin/clever`.
- **High memory usage or slow runs.** Lower concurrency with `CUJU_FLUENT_VERIFY_JOBS=2` and `CUJU_FLUENT_SMOKE_JOBS=1`. Never pass `--target c` to `clever run` on UI or gallery files, and never run unrestricted `clever test` without `--law "<test name>"` on files that import transitive `law` declarations.
- **Unmapped smoke error.** Adding a new `tests/*_smoke.clvr` file or `fun ...Smoke...(` entry requires adding a matching entry to `SMOKES` in `scripts/verify.sh`, because the `smoke` step fails closed on unmapped entries.
