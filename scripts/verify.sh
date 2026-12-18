#!/usr/bin/env bash
# Core verification for cuju-fluent (requires sibling ../cuju and ../cuju-icons-fluent checkouts).
#
#   scripts/verify.sh               # every core step, in order, stopping at the first failure
#   scripts/verify.sh STEP...       # only these steps, in the order given
#   scripts/verify.sh --list        # print the steps
#
# Core steps (the default, in this order):
#   prereqs  pinned clever toolchain, sibling manifests, and required CLI tools
#   fmt      clever fmt --check on every tracked .clvr file under src, tests, examples
#   check    bounded-parallel clever check across src, tests, examples/fluent_gallery/src
#   smoke    all tests/*.clvr smoke entries (fail-closed) plus src/ aggregate module smokes
#            (excludes examples/fluent_gallery/src/smoke/gallery_smoke.clvr; see SMOKES comment)
#
# Environment:
#   CUJU_FLUENT_VERIFY_JOBS     parallel clever check processes in 1..64 (default: min(nproc, 4))
#   CUJU_FLUENT_SMOKE_JOBS      parallel smoke processes in 1..16 (default: 2)
#   CUJU_FLUENT_SMOKE_TIMEOUT   per-smoke timeout in seconds in 1..86400 (default: 600)
#   CUJU_FLUENT_TIMEOUT_<STEP>  per-command timeout in seconds in 1..86400
#   CUJU_FLUENT_VERIFY_LOG_DIR  keep step logs in a unique `verify-run.XXXXXX` subdirectory here
#                               (relative to the calling directory; pre-existing files are never
#                               modified or deleted; default: temporary directory under TMPDIR,
#                               removed on success)
#   CLEVER                      path or command name of the pinned clever binary
#
# Adapted from Cuju's scripts/verify.sh and scripts/smoke.sh
# (MIT License, Copyright (c) 2026 Cuju contributors).
set -euo pipefail

caller_dir=$PWD
repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)

die() { echo "verify: $*" >&2; exit 1; }
note() { echo "verify: $*"; }

# Overflow-safe bounded positive integer validation (rejects empty, non-digits, leading zeros,
# and digit strings longer than max_value before numeric comparison).
validate_bounded_int() {
  local name=$1 value=$2 min_value=$3 max_value=$4
  case "$value" in
    '' | *[!0-9]* | 0*) die "$name must be an integer in $min_value..$max_value (got '$value')" ;;
  esac
  if [ "${#value}" -gt "${#max_value}" ] || [ "$value" -lt "$min_value" ] || [ "$value" -gt "$max_value" ]; then
    die "$name must be an integer in $min_value..$max_value (got '$value')"
  fi
}

# Whether file $1 holds exactly `1`, optionally followed by one newline.
prints_one() {
  printf '1' | cmp -s - "$1" || printf '1\n' | cmp -s - "$1"
}

# Validate `clever test <file> --law <target> --json --all` output strictly.
# Prints an error reason to stderr and returns non-zero on any mismatch or malformed JSON.
validate_test_json() {
  local json_file=$1 expected_source=$2 expected_test=$3
  python3 -E - "$json_file" "$expected_source" "$expected_test" <<'PY'
import json
import sys

def reject_duplicate_keys(pairs):
    result = {}
    for key, value in pairs:
        if key in result:
            raise ValueError(f"duplicate JSON object key: {key!r}")
        result[key] = value
    return result


def reject_nonstandard_constant(token):
    raise ValueError(f"nonstandard JSON constant: {token!r}")


json_path, expected_source, expected_test = sys.argv[1], sys.argv[2], sys.argv[3]
try:
    with open(json_path, "r", encoding="utf-8", errors="strict") as handle:
        payload = json.load(
            handle,
            object_pairs_hook=reject_duplicate_keys,
            parse_constant=reject_nonstandard_constant,
        )
except Exception as exc:
    sys.stderr.write(f"invalid JSON: {exc}\n")
    sys.exit(1)

if not isinstance(payload, dict):
    sys.stderr.write("root JSON value is not an object\n")
    sys.exit(1)

source = payload.get("source")
if source != expected_source:
    sys.stderr.write(f"source mismatch: got {source!r}, expected {expected_source!r}\n")
    sys.exit(1)

proven = payload.get("proven")
if not isinstance(proven, list) or len(proven) != 0:
    sys.stderr.write(f"expected proven == [], got {proven!r}\n")
    sys.exit(1)

laws = payload.get("laws")
if not isinstance(laws, list) or len(laws) != 0:
    sys.stderr.write(f"expected laws == [], got {laws!r}\n")
    sys.exit(1)

tests = payload.get("tests")
if not isinstance(tests, list) or len(tests) != 1:
    sys.stderr.write(f"expected exactly 1 test entry, got {tests!r}\n")
    sys.exit(1)

entry = tests[0]
if not isinstance(entry, dict):
    sys.stderr.write(f"test entry is not an object: {entry!r}\n")
    sys.exit(1)

if entry.get("test") != expected_test:
    sys.stderr.write(
        f"test name mismatch: got {entry.get('test')!r}, expected {expected_test!r}\n"
    )
    sys.exit(1)

if entry.get("status") != "ok":
    sys.stderr.write(f"test status is not 'ok': {entry.get('status')!r}\n")
    sys.exit(1)

inputs = entry.get("inputs")
if isinstance(inputs, bool) or not isinstance(inputs, int) or inputs <= 0:
    sys.stderr.write(f"expected positive integer inputs, got {inputs!r}\n")
    sys.exit(1)
PY
}

# Discover top-level non-private `fun ...Smoke...(` functions or `test "..."` blocks in a file.
# Fails closed on any I/O, encoding, or invocation error (never masks errors with `|| true`).
discover_smoke_entries() {
  local mode=$1 source_file=$2 output_file=$3
  python3 -E - "$mode" "$source_file" >"$output_file" <<'PY' \
    || die "smoke discovery failed ($mode) for $source_file"
import re
import sys

mode, path = sys.argv[1], sys.argv[2]
if mode == "fn":
    pattern = re.compile(r"^(?:export[ \t]+)?fun[ \t]+([A-Za-z0-9_]*Smoke[A-Za-z0-9_]*)\(")
elif mode == "test":
    pattern = re.compile(r'^test[ \t]+"([^"]+)"')
else:
    sys.stderr.write(f"unknown discovery mode: {mode}\n")
    sys.exit(2)

with open(path, "r", encoding="utf-8", errors="strict") as handle:
    for line in handle:
        match = pattern.match(line)
        if match is not None:
            sys.stdout.write(match.group(1) + "\n")
PY
}

# Worker mode for `smoke` (started by xargs with CLEVER and CUJU_FLUENT_SMOKE_WORKER_LOG_DIR set).
# Always exits 0 so xargs finishes every smoke; the parent decides pass/fail from the verdict files.
if [ "${1:-}" = "--run-smoke-one" ]; then
  [ "$#" -eq 5 ] || die "internal error: --run-smoke-one expects 4 arguments"
  entry_id=$2
  entry_kind=$3
  entry_file=$4
  entry_target=$5
  worker_log_dir=${CUJU_FLUENT_SMOKE_WORKER_LOG_DIR:?}
  worker_timeout=${CUJU_FLUENT_SMOKE_TIMEOUT:?}
  cd -- "$repo_root"
  stdout_log="$worker_log_dir/$entry_id.out"
  stderr_log="$worker_log_dir/$entry_id.err"
  result_file="$worker_log_dir/$entry_id.result"
  rm -f -- "$result_file"
  started=$(date +%s)
  set +e
  if [ "$entry_kind" = "run" ]; then
    timeout --kill-after=30 "$worker_timeout" "${CLEVER:?}" run "$entry_file" "$entry_target" \
      >"$stdout_log" 2>"$stderr_log" </dev/null
    status=$?
  elif [ "$entry_kind" = "test" ]; then
    timeout --kill-after=30 "$worker_timeout" "${CLEVER:?}" test "$entry_file" --law "$entry_target" --json --all \
      >"$stdout_log" 2>"$stderr_log" </dev/null
    status=$?
  else
    status=2
  fi
  set -e
  elapsed=$(( $(date +%s) - started ))
  if [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; then
    verdict="FAIL (timeout after ${worker_timeout}s)"
  elif [ "$status" -ne 0 ]; then
    verdict="FAIL (exit $status)"
  elif [ "$entry_kind" = "run" ]; then
    if prints_one "$stdout_log"; then
      verdict="PASS"
    else
      verdict="FAIL (printed '$(head -c 200 -- "$stdout_log" | tr '\n' '|')', expected '1')"
    fi
  elif [ "$entry_kind" = "test" ]; then
    if validation_error=$(validate_test_json "$stdout_log" "$entry_file" "$entry_target" 2>&1); then
      verdict="PASS"
    else
      validation_error=$(printf '%s' "$validation_error" | tr '\n\t' '  ' | head -c 200)
      verdict="FAIL (invalid test JSON: '${validation_error}')"
    fi
  else
    verdict="FAIL (unknown smoke kind '$entry_kind')"
  fi
  printf '%s\t%s\t%s\t%s\t%ss\t%s\n' \
    "$entry_id" "$entry_kind" "$entry_file" "$entry_target" "$elapsed" "$verdict" >"$result_file"
  printf '%s  [%s] %s (%s, %ss)\n' "$verdict" "$entry_kind" "$entry_target" "$entry_file" "$elapsed"
  exit 0
fi

cd -- "$repo_root"

CORE_STEPS=(prereqs fmt check smoke)
FMT_ROOTS=(src tests examples)
CHECK_ROOTS=(src tests examples/fluent_gallery/src)

# Single authoritative smoke table: `kind|file|target`
# - Every tests/*.clvr file MUST appear here (fail-closed).
# - Every non-private top-level `fun ...Smoke...(` in tests/*.clvr MUST appear here.
# - Every `test "..."` in a test-only tests/*.clvr file MUST appear here.
# - Also runs the 11 aggregate src/ module smokes.
# - Intentionally excludes `examples/fluent_gallery/src/smoke/gallery_smoke.clvr` from this core
#   gate due to CI runner memory and runtime budgets (gallery sources are still format-checked by
#   `fmt` and typechecked by `check`; see `README.md` for the manual gallery smoke command).
SMOKES=(
  # tests/*.clvr (all 40 files)
  "run|tests/a11y_actions_smoke.clvr|a11yActionsButtonsSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsSelectionSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsTextsSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsPickersSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsCollectionsSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsZoomSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsContainersSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsNavigationSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsTabsSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsMenusSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsSurfacesSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11yActionsDisabledSmoke"
  "run|tests/a11y_actions_smoke.clvr|a11ySetValueSmoke"
  "run|tests/annotated_scroll_bar_smoke.clvr|annotatedScrollBarSmoke"
  "run|tests/button_loading_smoke.clvr|buttonLoadingSmoke"
  "run|tests/calendar_view_smoke.clvr|runCalendarViewSmoke"
  "run|tests/collapsible_pane_smoke.clvr|collapsiblePaneSmoke"
  "run|tests/color_picker_smoke.clvr|colorPickerSmoke"
  "run|tests/combo_box_smoke.clvr|comboBoxSmoke"
  "run|tests/curved_elevation_smoke.clvr|main"
  "run|tests/fluent_new_controls_smoke.clvr|fluentNewControlsSmoke"
  "run|tests/grid_view_smoke.clvr|gridViewSmoke"
  "run|tests/icon_theme_smoke.clvr|iconThemeSmoke"
  "run|tests/keyed_tab_drag_smoke.clvr|keyedTabDragSmoke"
  "run|tests/keyed_tab_view_smoke.clvr|main"
  "run|tests/list_focus_smoke.clvr|listFocusSmoke"
  "run|tests/list_type_ahead_smoke.clvr|listTypeAheadSmoke"
  "run|tests/nav_extras_smoke.clvr|runNavExtrasSmoke"
  "run|tests/nav_pill_smoke.clvr|navPillSmoke"
  "run|tests/overlays_covered_smoke.clvr|overlaysCoveredSmoke"
  "run|tests/overlays_dialog_size_smoke.clvr|overlaysDialogSizeSmoke"
  "run|tests/overlays_focus_smoke.clvr|overlaysFocusSmoke"
  "run|tests/overlays_modal_smoke.clvr|overlaysModalSmoke"
  "run|tests/overlays_nesting_smoke.clvr|overlaysNestingSmoke"
  "run|tests/overlays_sibling_smoke.clvr|overlaysSiblingSmoke"
  "run|tests/pager_smoke.clvr|pagerSmoke"
  "run|tests/pickers_smoke.clvr|runPickersSmoke"
  "run|tests/scrollbar_integration_smoke.clvr|scrollbarIntegrationSmoke"
  "run|tests/semantic_collections_smoke.clvr|runSemanticCollectionsSmoke"
  "run|tests/slider_progress_geometry_smoke.clvr|sliderProgressGeometrySmoke"
  "run|tests/split_panel_controlled_ratio_smoke.clvr|splitPanelControlledRatioSmoke"
  "run|tests/tab_keys_smoke.clvr|tabKeysSmoke"
  "run|tests/table_view_smoke.clvr|tableViewSmoke"
  "run|tests/text_area_doc_smoke.clvr|textAreaDocSmoke"
  "run|tests/text_area_smoke.clvr|textAreaSmoke"
  "run|tests/text_box_elevation_smoke.clvr|textBoxElevationSmoke"
  "run|tests/text_ime_smoke.clvr|textImeSmoke"
  "run|tests/text_placeholder_smoke.clvr|textPlaceholderSmoke"
  "run|tests/toast_page_smoke.clvr|toastPageSmoke"
  "run|tests/toggle_split_button_smoke.clvr|toggleSplitButtonSmoke"
  "run|tests/tool_tip_smoke.clvr|toolTipSmoke"
  "test|tests/widget_overflow_smoke.clvr|narrow segmented, selector bar, breadcrumb, title bar, tab view clip cleanly"
  "test|tests/widget_overflow_smoke.clvr|teaching tip wraps long text and stays inside narrow viewport"
  "test|tests/widget_overflow_smoke.clvr|settings card and expander item stack cleanly at narrow width and stay single-row on desktop"
  "test|tests/widget_overflow_smoke.clvr|narrow command bar overflows excess primary commands and menu bar clips"
  "test|tests/widget_overflow_smoke.clvr|narrow pager control, color picker, calendar view and date picker stay within bounds"
  # src/ aggregate module smokes (all 11)
  "run|src/theming/pure.clvr|pureThemeSmoke"
  "run|src/theming/tokens_smoke.clvr|tokensSmoke"
  "run|src/theming/chrome_smoke.clvr|chromeSmoke"
  "run|src/primitives/smoke.clvr|primitivesSmoke"
  "run|src/inputs/smoke.clvr|inputsSmoke"
  "run|src/navigation/smoke.clvr|navigationSmoke"
  "run|src/navigation/pager_split_smoke.clvr|navExtrasSmoke"
  "run|src/feedback/smoke.clvr|feedbackSmoke"
  "run|src/overlays/smoke.clvr|overlaysSmoke"
  "run|src/collections/smoke.clvr|collectionsSmoke"
  "run|src/pickers/smoke.clvr|pickersSmoke"
)

if [ "${1:-}" = "--list" ]; then
  echo "core: ${CORE_STEPS[*]}"
  exit 0
fi

default_jobs=$(nproc 2>/dev/null || echo 1)
case "$default_jobs" in '' | *[!0-9]* | 0*) default_jobs=1 ;; esac
if [ "${#default_jobs}" -gt 2 ] || [ "$default_jobs" -gt 4 ]; then default_jobs=4; fi

# Return env var $1 if set (even if empty, so empty values are rejected by validation), else $2.
env_or_default() {
  local name=$1 fallback=$2
  if [ -z "${!name+x}" ]; then
    printf '%s' "$fallback"
  else
    printf '%s' "${!name}"
  fi
}

jobs=$(env_or_default CUJU_FLUENT_VERIFY_JOBS "$default_jobs")
smoke_jobs=$(env_or_default CUJU_FLUENT_SMOKE_JOBS 2)
smoke_timeout=$(env_or_default CUJU_FLUENT_SMOKE_TIMEOUT 600)

validate_bounded_int CUJU_FLUENT_VERIFY_JOBS "$jobs" 1 64
validate_bounded_int CUJU_FLUENT_SMOKE_JOBS "$smoke_jobs" 1 16
validate_bounded_int CUJU_FLUENT_SMOKE_TIMEOUT "$smoke_timeout" 1 86400

step_timeout() {
  local name="CUJU_FLUENT_TIMEOUT_${1^^}"
  local value
  value=$(env_or_default "$name" "$2")
  validate_bounded_int "$name" "$value" 1 86400
  echo "$value"
}

probe_version() {
  local output
  output=$(timeout --kill-after=10 30 "$@" </dev/null 2>&1) \
    || die "prerequisite probe failed: $*"
  printf '%s\n' "$output" | head -n 1
}

read_toolchain_pin() {
  local pin_file=$1 value
  [ -f "$pin_file" ] || die "missing toolchain pin file: $pin_file"
  value=$(sed -e 's/#.*//' -e 's/[[:space:]]//g' "$pin_file" | grep -v '^$' | head -n 1)
  [[ "$value" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "$pin_file holds no valid version: '$value'"
  echo "$value"
}

lookup_clever() {
  local label=$1 found=$2
  if [[ $found != */* ]]; then
    found=$(cd -- "$caller_dir" && type -P -- "$found") \
      || die "$label '$2' not found on PATH"
  elif [[ $found != /* ]]; then
    found=$caller_dir/$found
  fi
  if [ ! -f "$found" ] || [ ! -x "$found" ]; then
    die "$label '$2' is not an executable file"
  fi
  realpath -e -- "$found"
}

unwrap_clever() {
  local label=$1 candidate=$2 output lines directory target
  if ! output=$(cd -- "$repo_root" && timeout --kill-after=10 60 "$candidate" toolchain show 2>/dev/null </dev/null); then
    if [[ ${output%%$'\n'*} == *"not installed"* ]]; then
      die "$label is the clever toolchain shim ($candidate); for $repo_root it says: ${output%%$'\n'*}"
    fi
    echo "$candidate"
    return 0
  fi
  lines=$(printf '%s\n' "$output" | wc -l)
  directory=${output#*$'\n'}
  if [ "$lines" -ne 2 ] || [[ ${output%%$'\n'*} != [0-9]*" ("*")" ]] || [[ $directory != /* ]]; then
    die "$label ($candidate): unexpected 'toolchain show' output from $repo_root"
  fi
  target=$directory/bin/clever
  if [ ! -f "$target" ] || [ ! -x "$target" ]; then
    die "$label ($candidate) selects $directory, which has no executable bin/clever"
  fi
  target=$(realpath -e -- "$target")
  if (cd -- "$repo_root" && timeout --kill-after=10 60 "$target" toolchain show) >/dev/null 2>&1 </dev/null; then
    die "$label ($candidate) selects $target, which is itself a toolchain shim"
  fi
  echo "verify: $label ($candidate) is the clever toolchain shim; using $target" >&2
  echo "$target"
}

resolve_clever() {
  local wanted_version gallery_version chosen directory actual_version
  command -v timeout >/dev/null 2>&1 || die "GNU timeout not found"
  command -v realpath >/dev/null 2>&1 || die "realpath not found"
  wanted_version=$(read_toolchain_pin "$repo_root/clever-toolchain")
  gallery_version=$(read_toolchain_pin "$repo_root/examples/fluent_gallery/clever-toolchain")
  [ "$wanted_version" = "$gallery_version" ] \
    || die "toolchain pin mismatch: ./clever-toolchain=$wanted_version vs examples/fluent_gallery/clever-toolchain=$gallery_version"

  if [ -n "${CLEVER:-}" ]; then
    chosen=$(lookup_clever CLEVER "$CLEVER")
    chosen=$(unwrap_clever CLEVER "$chosen")
  else
    chosen=$(lookup_clever "clever on PATH" clever)
    chosen=$(unwrap_clever "clever on PATH" "$chosen")
  fi

  for directory in / "$repo_root"; do
    actual_version=$(cd -- "$directory" && timeout --kill-after=10 60 "$chosen" --version </dev/null) \
      || die "'$chosen --version' failed in $directory"
    case "$actual_version" in
      "clever $wanted_version "* | "clever $wanted_version") ;;
      *)
        die "clever-toolchain pins $wanted_version but '$chosen --version' in $directory says: $actual_version"
        ;;
    esac
  done
  echo "$chosen"
}

# Fail-closed file enumeration into a NUL-delimited file (never discards exit status via pipes or
# process substitution).
collect_files() {
  local output_file=$1 extension=$2
  shift 2
  local raw_file="$output_file.raw"
  local git_top=""
  if git_top=$(git rev-parse --show-toplevel 2>/dev/null) && [ "$git_top" = "$repo_root" ]; then
    local pathspecs=() root
    for root in "$@"; do pathspecs+=("$root/*.$extension"); done
    git ls-files -z --cached --others --exclude-standard -- "${pathspecs[@]}" >"$raw_file" \
      || die "git ls-files failed for $*"
    : >"$output_file"
    local file
    while IFS= read -r -d '' file; do
      if [ -f "$file" ]; then printf '%s\0' "$file"; fi
    done <"$raw_file" >"$output_file"
    rm -f -- "$raw_file"
  else
    find "$@" \( -name target -o -name node_modules -o -name .clever -o -name out -o -name dist \) -prune \
      -o -type f -name "*.$extension" -print0 >"$output_file" \
      || die "find failed for $*"
  fi
}

count_nul_entries() {
  local file=$1 count
  count=$(tr -cd '\0' <"$file" | wc -c)
  echo "${count//[[:space:]]/}"
}

# ---- steps ---------------------------------------------------------------------------------

step_prereqs() {
  local missing=0
  need() {
    if ! command -v "$1" >/dev/null 2>&1; then
      echo "  missing: $1 ($2)" >&2
      missing=1
    fi
  }
  need timeout "GNU coreutils"
  need xargs "GNU findutils"
  need cmp "GNU diffutils"
  need realpath "GNU coreutils"
  need mktemp "GNU coreutils"
  need python3 "Python 3"
  need sed "POSIX sed"
  need grep "POSIX grep"
  [ "$missing" -eq 0 ] || die "missing prerequisites"

  local root_pin gallery_pin
  root_pin=$(read_toolchain_pin "$repo_root/clever-toolchain")
  gallery_pin=$(read_toolchain_pin "$repo_root/examples/fluent_gallery/clever-toolchain")
  [ "$root_pin" = "$gallery_pin" ] \
    || die "toolchain pin mismatch: ./clever-toolchain=$root_pin vs examples/fluent_gallery/clever-toolchain=$gallery_pin"

  local clever_version timeout_version xargs_version python_version
  clever_version=$(probe_version "$CLEVER" --version)
  timeout_version=$(probe_version timeout --version)
  xargs_version=$(probe_version xargs --version)
  python_version=$(probe_version python3 -E --version)
  note "clever: $CLEVER ($clever_version; pin=$root_pin; bare \`clever\` on PATH: $(type -P clever))"
  note "tools: $timeout_version; $xargs_version; $python_version"

  local sibling
  for sibling in ../cuju/clever.toml ../cuju-icons-fluent/clever.toml; do
    [ -f "$repo_root/$sibling" ] \
      || die "missing sibling package manifest '$sibling' (expected sibling checkouts beside cuju-fluent)"
  done
  note "sibling manifests ok: ../cuju/clever.toml, ../cuju-icons-fluent/clever.toml"
}

step_fmt() {
  local timeout_seconds files_list count
  timeout_seconds=$(step_timeout fmt 600)
  files_list="$log_dir/fmt-files.nul"
  collect_files "$files_list" clvr "${FMT_ROOTS[@]}"
  count=$(count_nul_entries "$files_list")
  [ "$count" -gt 0 ] || die "no .clvr files found under ${FMT_ROOTS[*]}"
  note "clever fmt --check on $count files under ${FMT_ROOTS[*]} (timeout=${timeout_seconds}s)"
  xargs -0 timeout --kill-after=30 "$timeout_seconds" "$CLEVER" fmt --check <"$files_list"
}

step_check() {
  local timeout_seconds files_list count failures check_logs
  timeout_seconds=$(step_timeout check 900)
  files_list="$log_dir/check-files.nul"
  collect_files "$files_list" clvr "${CHECK_ROOTS[@]}"
  count=$(count_nul_entries "$files_list")
  [ "$count" -gt 0 ] || die "no .clvr files found under ${CHECK_ROOTS[*]}"
  note "clever check on $count files under ${CHECK_ROOTS[*]} (jobs=$jobs, timeout=${timeout_seconds}s each)"
  check_logs="$log_dir/check"
  mkdir -p -- "$check_logs"
  # shellcheck disable=SC2016  # worker expands its own variables
  CHECK_LOGS=$check_logs CHECK_TIMEOUT=$timeout_seconds xargs -0 -n 1 -P "$jobs" bash -c '
      log="$CHECK_LOGS/$(printf "%s" "$1" | tr "/" "_").log"
      if timeout --kill-after=30 "$CHECK_TIMEOUT" "$CLEVER" check "$1" >"$log" 2>&1 </dev/null; then
        exit 0
      else
        status=$?
        touch "$log.failed"
        { echo "FAIL (exit $status): clever check $1"; sed "s/^/    /" "$log"; } >&2
        exit 1
      fi' _ <"$files_list" \
    || {
      failures=$(find "$check_logs" -maxdepth 1 -name '*.failed' | wc -l)
      die "clever check failed ($failures of $count files; logs in $check_logs)"
    }
  note "clever check: $count files ok"
}

step_smoke() {
  command -v python3 >/dev/null 2>&1 || die "python3 not found"
  local smoke_logs="$log_dir/smoke"
  mkdir -p -- "$smoke_logs"

  # Fail-closed validation of SMOKES against tests/*.clvr
  local -A mapped_files=()
  local -A mapped_run_files=()
  local -A mapped_run_keys=()
  local -A mapped_test_keys=()
  local entry kind file target idx=0
  local manifest="$smoke_logs/manifest.nul"
  : >"$manifest"

  for entry in "${SMOKES[@]}"; do
    IFS='|' read -r kind file target <<<"$entry"
    [ -f "$file" ] || die "mapped smoke file is missing: $file"
    case "$kind" in
      run)
        grep -qF "fun $target(" "$file" || die "smoke function '$target' not found in $file"
        [ -z "${mapped_run_keys["$file|$target"]:-}" ] || die "duplicate smoke entry: $file|$target"
        mapped_run_keys["$file|$target"]=1
        mapped_run_files["$file"]=1
        ;;
      test)
        grep -qF "test \"$target\"" "$file" || die "smoke test '$target' not found in $file"
        [ -z "${mapped_test_keys["$file|$target"]:-}" ] || die "duplicate smoke test: $file|$target"
        mapped_test_keys["$file|$target"]=1
        ;;
      *)
        die "unknown smoke kind '$kind' in SMOKES entry '$entry'"
        ;;
    esac
    mapped_files["$file"]=1
    idx=$((idx + 1))
    printf '%s\0%s\0%s\0%s\0' "$(printf 's%03d' "$idx")" "$kind" "$file" "$target" >>"$manifest"
  done

  local unmapped=0 test_file fn_name test_name
  local tests_list="$smoke_logs/tests-files.nul"
  collect_files "$tests_list" clvr tests
  while IFS= read -r -d '' test_file; do
    if [ -z "${mapped_files["$test_file"]:-}" ]; then
      echo "verify: unmapped smoke file $test_file: add it to SMOKES in scripts/verify.sh" >&2
      unmapped=1
    fi
    # Every non-private top-level `fun ...Smoke...(` in tests/*.clvr must be mapped.
    local fn_list="$smoke_logs/discovered-fns.txt"
    discover_smoke_entries fn "$test_file" "$fn_list"
    while IFS= read -r fn_name; do
      [ -n "$fn_name" ] || continue
      if [ -z "${mapped_run_keys["$test_file|$fn_name"]:-}" ]; then
        echo "verify: unmapped smoke entry $fn_name in $test_file: add it to SMOKES in scripts/verify.sh" >&2
        unmapped=1
      fi
    done <"$fn_list"
    # In test-only files (no mapped run entry), every `test "..."` block must be mapped.
    if [ -z "${mapped_run_files["$test_file"]:-}" ]; then
      local test_block_list="$smoke_logs/discovered-tests.txt"
      discover_smoke_entries test "$test_file" "$test_block_list"
      while IFS= read -r test_name; do
        [ -n "$test_name" ] || continue
        if [ -z "${mapped_test_keys["$test_file|$test_name"]:-}" ]; then
          echo "verify: unmapped smoke test \"$test_name\" in $test_file: add it to SMOKES in scripts/verify.sh" >&2
          unmapped=1
        fi
      done <"$test_block_list"
    fi
  done <"$tests_list"
  [ "$unmapped" -eq 0 ] || die "unmapped smoke files or entries found under tests/"

  note "running ${#SMOKES[@]} smoke entries (jobs=$smoke_jobs, timeout=${smoke_timeout}s each, logs in $smoke_logs)"
  CUJU_FLUENT_SMOKE_WORKER_LOG_DIR=$smoke_logs \
    CUJU_FLUENT_SMOKE_TIMEOUT=$smoke_timeout \
    xargs -0 -n 4 -P "$smoke_jobs" bash "$repo_root/scripts/verify.sh" --run-smoke-one <"$manifest" \
    || die "smoke worker pool failed (xargs exit $?)"

  local failed=0 i=0 entry_id res_file r_id r_kind r_file r_target r_elapsed r_verdict
  echo
  echo "smoke summary:"
  for entry in "${SMOKES[@]}"; do
    i=$((i + 1))
    entry_id=$(printf 's%03d' "$i")
    IFS='|' read -r kind file target <<<"$entry"
    res_file="$smoke_logs/$entry_id.result"
    if [ ! -f "$res_file" ]; then
      echo "  FAIL (no result)  [$kind] $target ($file)"
      failed=$((failed + 1))
      continue
    fi
    IFS=$'\t' read -r r_id r_kind r_file r_target r_elapsed r_verdict <"$res_file"
    printf '  %-6s %-4s %6s  %s  (%s)\n' "${r_verdict%% *}" "$r_kind" "$r_elapsed" "$r_target" "$r_file"
    if [ "$r_verdict" != "PASS" ]; then
      failed=$((failed + 1))
      echo "    $r_verdict"
      echo "    --- stdout (last 20 lines) ---"
      tail -n 20 -- "$smoke_logs/$r_id.out" | sed 's/^/    /'
      echo "    --- stderr (last 20 lines) ---"
      tail -n 20 -- "$smoke_logs/$r_id.err" | sed 's/^/    /'
    fi
  done

  if [ "$failed" -ne 0 ]; then
    die "smoke failed ($failed of ${#SMOKES[@]}; logs in $smoke_logs)"
  fi
  note "smoke: all ${#SMOKES[@]} entries passed"
}

# ---- driver --------------------------------------------------------------------------------

steps=("$@")
if [ "${#steps[@]}" -eq 0 ]; then steps=("${CORE_STEPS[@]}"); fi
for step in "${steps[@]}"; do
  case " ${CORE_STEPS[*]} " in
    *" $step "*) ;;
    *) die "unknown step '$step' (scripts/verify.sh --list)" ;;
  esac
done

for variable in CLEVER_TOOLCHAIN CLEVER_TOOLCHAIN_VERSION CLEVER_STD; do
  if [ -n "${!variable+set}" ]; then
    note "ignoring $variable=${!variable} (the pin in clever-toolchain applies)"
    unset "$variable"
  fi
done

# Non-destructive log isolation: when CUJU_FLUENT_VERIFY_LOG_DIR is provided, always allocate a
# unique script-owned `verify-run.XXXXXX` subdirectory beneath it so pre-existing files are never
# modified or deleted.
keep_logs=1
if [ -n "${CUJU_FLUENT_VERIFY_LOG_DIR:-}" ]; then
  base_log_dir=$(cd -- "$caller_dir" && mkdir -p -- "$CUJU_FLUENT_VERIFY_LOG_DIR" && cd -- "$CUJU_FLUENT_VERIFY_LOG_DIR" && pwd -P) \
    || die "cannot create CUJU_FLUENT_VERIFY_LOG_DIR '$CUJU_FLUENT_VERIFY_LOG_DIR'"
  log_dir=$(mktemp -d -- "$base_log_dir/verify-run.XXXXXX") \
    || die "cannot create run log directory under '$base_log_dir'"
else
  log_dir=$(cd -- "$caller_dir" && temporary=$(mktemp -d -- "${TMPDIR:-/tmp}/cuju-fluent-verify.XXXXXX") && cd -- "$temporary" && pwd -P) \
    || die "cannot create temporary log directory under '${TMPDIR:-/tmp}'"
  keep_logs=0
fi

CLEVER=$(resolve_clever)
mkdir -p -- "$log_dir/bin"
ln -sfn -- "$CLEVER" "$log_dir/bin/clever"
PATH="$log_dir/bin:$PATH"
export CLEVER PATH
note "clever: $CLEVER (and \`clever\` on PATH via $log_dir/bin)"

note "steps: ${steps[*]}; logs in $log_dir"
for step in "${steps[@]}"; do
  echo
  echo "==> $step"
  started=$(date +%s)
  set +e
  ( set -e; "step_$step" )
  status=$?
  set -e
  if [ "$status" -ne 0 ]; then
    echo "verify: step '$step' FAILED (exit $status) after $(( $(date +%s) - started ))s (logs in $log_dir)" >&2
    exit 1
  fi
  echo "<== $step ok ($(( $(date +%s) - started ))s)"
done

echo
note "all steps passed: ${steps[*]}"
if [ "$keep_logs" -eq 0 ]; then rm -rf -- "$log_dir"; fi
