# zsh-package-json-scripts
# Oh My Zsh plugin that completes package.json scripts for npm/yarn/pnpm/bun.

typeset -g __PJS_CACHE_FILE=""
typeset -g __PJS_CACHE_MTIME=""
typeset -ga __PJS_CACHE_LINES=()

: ${PJS_SEARCH_UPWARD:=0}
: ${PJS_ENABLE_RUN_PAIR:=1}
: ${PJS_ENABLE_DIRECT_YARN:=0}

__pjs_package_file() {
  local dir="$PWD"

  if [[ "$PJS_SEARCH_UPWARD" == "1" ]]; then
    while [[ "$dir" != "/" ]]; do
      if [[ -f "$dir/package.json" ]]; then
        print -r -- "$dir/package.json"
        return 0
      fi
      dir="${dir:h}"
    done
    return 1
  fi

  [[ -f "$dir/package.json" ]] && print -r -- "$dir/package.json"
}

__pjs_mtime() {
  local file="$1"
  stat -f '%m' "$file" 2>/dev/null || stat -c '%Y' "$file" 2>/dev/null
}

__pjs_load_scripts() {
  local file="$(__pjs_package_file)" mtime
  [[ -n "$file" ]] || return 1

  mtime="$(__pjs_mtime "$file")"
  if [[ "$file" == "$__PJS_CACHE_FILE" && "$mtime" == "$__PJS_CACHE_MTIME" ]]; then
    return 0
  fi

  __PJS_CACHE_FILE="$file"
  __PJS_CACHE_MTIME="$mtime"
  __PJS_CACHE_LINES=()

  if ! command -v node >/dev/null 2>&1; then
    return 1
  fi

  local -a lines
  lines=("${(@f)$(node -e '
const fs = require("fs");
const file = process.argv[1];
try {
  const pkg = JSON.parse(fs.readFileSync(file, "utf8"));
  const scripts = pkg && typeof pkg.scripts === "object" && pkg.scripts ? pkg.scripts : {};
  for (const [name, value] of Object.entries(scripts)) {
    const description = String(value).replace(/\s+/g, " ").trim();
    console.log(`${name}\t${description}`);
  }
} catch {
  process.exit(0);
}
' "$file" 2>/dev/null)}")

  __PJS_CACHE_LINES=("${lines[@]}")
  (( ${#__PJS_CACHE_LINES[@]} ))
}

__pjs_script_completion() {
  __pjs_load_scripts || return 1

  local line name description
  local -a candidates descriptions

  for line in "${__PJS_CACHE_LINES[@]}"; do
    name="${line%%$'\t'*}"
    description="${line#*$'\t'}"
    candidates+=("$name")
    descriptions+=("${description:-package.json script}")
  done

  (( ${#candidates[@]} )) && compadd -d descriptions -a candidates
}

__pjs_run_pair_completion() {
  [[ "$PJS_ENABLE_RUN_PAIR" == "1" ]] || return 1
  __pjs_load_scripts || return 1

  local line name description
  local -a candidates descriptions

  for line in "${__PJS_CACHE_LINES[@]}"; do
    name="${line%%$'\t'*}"
    description="${line#*$'\t'}"
    candidates+=("run $name")
    descriptions+=("${description:-package.json script}")
  done

  # -Q prevents zsh from escaping the space, so accepting a candidate inserts
  # "run android" as two shell words instead of "run\ android".
  (( ${#candidates[@]} )) && compadd -Q -d descriptions -a candidates
}

__pjs_direct_yarn_completion() {
  [[ "$PJS_ENABLE_DIRECT_YARN" == "1" ]] || return 1
  __pjs_script_completion
}

_package_json_scripts_npm() {
  if (( CURRENT == 2 )); then
    __pjs_run_pair_completion && return 0
  fi

  if [[ "${words[2]}" == "run" || "${words[2]}" == "run-script" ]] && (( CURRENT == 3 )); then
    __pjs_script_completion && return 0
  fi

  _default
}

_package_json_scripts_yarn() {
  if (( CURRENT == 2 )); then
    local matched=1
    __pjs_run_pair_completion && matched=0
    __pjs_direct_yarn_completion && matched=0
    return "$matched"
  fi

  if [[ "${words[2]}" == "run" ]] && (( CURRENT == 3 )); then
    __pjs_script_completion && return 0
  fi

  _default
}

_package_json_scripts_pnpm() {
  if (( CURRENT == 2 )); then
    __pjs_run_pair_completion && return 0
  fi

  if [[ "${words[2]}" == "run" ]] && (( CURRENT == 3 )); then
    __pjs_script_completion && return 0
  fi

  _default
}

_package_json_scripts_bun() {
  if (( CURRENT == 2 )); then
    __pjs_run_pair_completion && return 0
  fi

  if [[ "${words[2]}" == "run" ]] && (( CURRENT == 3 )); then
    __pjs_script_completion && return 0
  fi

  _default
}

compdef _package_json_scripts_npm npm
compdef _package_json_scripts_yarn yarn
compdef _package_json_scripts_pnpm pnpm
compdef _package_json_scripts_bun bun
