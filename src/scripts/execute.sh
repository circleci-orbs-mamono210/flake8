#!/bin/bash
set -eo pipefail

FLAKE8_ARGS=()
EXTRA_ARGS=()
TARGETS=()

is_true() {
  case "${1,,}" in
    true | 1 | yes | on)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# flake8 accepts --isolated together with --config and then silently ignores
# --config, which makes a misconfigured job look like a passing one. Refuse
# the combination instead of letting the config file be dropped.
if is_true "${PARAM_ISOLATED}" && [ -n "${PARAM_CONFIG_FILE}" ]; then
  echo \
    "'isolated' ignores every config file, so it cannot be combined with 'config-file'." \
    >&2
  exit 1
fi

if is_true "${PARAM_ISOLATED}"; then
  FLAKE8_ARGS+=('--isolated')
fi

if [ -n "${PARAM_CONFIG_FILE}" ]; then
  FLAKE8_ARGS+=('--config' "${PARAM_CONFIG_FILE}")
fi

if [ -n "${PARAM_APPEND_CONFIG_FILE}" ]; then
  FLAKE8_ARGS+=('--append-config' "${PARAM_APPEND_CONFIG_FILE}")
fi

if [ -n "${PARAM_REQUIRE_PLUGINS}" ]; then
  FLAKE8_ARGS+=('--require-plugins' "${PARAM_REQUIRE_PLUGINS}")
fi

if [ -n "${PARAM_SELECTED_CODES}" ]; then
  FLAKE8_ARGS+=('--select' "${PARAM_SELECTED_CODES}")
fi

if [ -n "${PARAM_EXTEND_SELECTED_CODES}" ]; then
  FLAKE8_ARGS+=('--extend-select' "${PARAM_EXTEND_SELECTED_CODES}")
fi

if [ -n "${PARAM_IGNORED_CODES}" ]; then
  FLAKE8_ARGS+=('--ignore' "${PARAM_IGNORED_CODES}")
fi

if [ -n "${PARAM_EXTEND_IGNORED_CODES}" ]; then
  FLAKE8_ARGS+=('--extend-ignore' "${PARAM_EXTEND_IGNORED_CODES}")
fi

if [ -n "${PARAM_PER_FILE_IGNORES}" ]; then
  FLAKE8_ARGS+=('--per-file-ignores' "${PARAM_PER_FILE_IGNORES}")
fi

if [ -n "${PARAM_EXCLUDED_PATHS}" ]; then
  FLAKE8_ARGS+=('--exclude' "${PARAM_EXCLUDED_PATHS}")
fi

if [ -n "${PARAM_EXTEND_EXCLUDED_PATHS}" ]; then
  FLAKE8_ARGS+=('--extend-exclude' "${PARAM_EXTEND_EXCLUDED_PATHS}")
fi

if [ -n "${PARAM_FILENAME_PATTERNS}" ]; then
  FLAKE8_ARGS+=('--filename' "${PARAM_FILENAME_PATTERNS}")
fi

if [ -n "${PARAM_MAX_LINE_LENGTH}" ]; then
  FLAKE8_ARGS+=('--max-line-length' "${PARAM_MAX_LINE_LENGTH}")
fi

if [ -n "${PARAM_MAX_DOC_LENGTH}" ]; then
  FLAKE8_ARGS+=('--max-doc-length' "${PARAM_MAX_DOC_LENGTH}")
fi

if [ -n "${PARAM_MAX_COMPLEXITY}" ]; then
  FLAKE8_ARGS+=('--max-complexity' "${PARAM_MAX_COMPLEXITY}")
fi

if is_true "${PARAM_DISABLE_NOQA}"; then
  FLAKE8_ARGS+=('--disable-noqa')
fi

if is_true "${PARAM_DOCTESTS}"; then
  FLAKE8_ARGS+=('--doctests')
fi

if is_true "${PARAM_SHOW_SOURCE}"; then
  FLAKE8_ARGS+=('--show-source')
fi

if is_true "${PARAM_STATISTICS}"; then
  FLAKE8_ARGS+=('--statistics')
fi

if is_true "${PARAM_COUNT}"; then
  FLAKE8_ARGS+=('--count')
fi

if [ -n "${PARAM_FORMAT}" ]; then
  FLAKE8_ARGS+=('--format' "${PARAM_FORMAT}")
fi

case "${PARAM_COLOR}" in
  always | never)
    FLAKE8_ARGS+=('--color' "${PARAM_COLOR}")
    ;;
  *)
    ;;
esac

if [ -n "${PARAM_JOBS}" ]; then
  FLAKE8_ARGS+=('--jobs' "${PARAM_JOBS}")
fi

if is_true "${PARAM_VERBOSE}"; then
  FLAKE8_ARGS+=('--verbose')
fi

# flake8 opens the output file in append mode, so a second execute step
# reusing the same path would stack its report on top of the earlier one.
# Truncate it first so each step produces a self contained artifact.
if [ -n "${PARAM_OUTPUT_FILE}" ]; then
  mkdir -p "$(dirname "${PARAM_OUTPUT_FILE}")"
  : > "${PARAM_OUTPUT_FILE}"

  FLAKE8_ARGS+=('--output-file' "${PARAM_OUTPUT_FILE}")

  if is_true "${PARAM_TEE}"; then
    FLAKE8_ARGS+=('--tee')
  fi
fi

if is_true "${PARAM_EXIT_ZERO}"; then
  FLAKE8_ARGS+=('--exit-zero')
fi

# Split extra-args on shell whitespace without evaluating shell syntax or
# performing pathname expansion.
if [ -n "${PARAM_EXTRA_ARGS}" ]; then
  read -r -a EXTRA_ARGS <<< "${PARAM_EXTRA_ARGS}"
  FLAKE8_ARGS+=("${EXTRA_ARGS[@]}")
fi

# Split targets on shell whitespace without performing pathname expansion.
# Paths containing whitespace are not supported by this parameter format.
read -r -a TARGETS <<< "${PARAM_TARGETS}"

printf 'PARAM_EXIT_ZERO=%q\n' "${PARAM_EXIT_ZERO}"
printf 'Command:'
printf ' %q' flake8 "${FLAKE8_ARGS[@]}" "${TARGETS[@]}"
printf '\n'

STATUS=0

set +e
flake8 "${FLAKE8_ARGS[@]}" "${TARGETS[@]}"
STATUS=$?
set -e

# flake8 applies --exit-zero to reported violations only. A missing config
# file, a missing required plugin and a command line error all keep their
# non-zero status, so no extra handling is needed to keep them failing.
exit "${STATUS}"
