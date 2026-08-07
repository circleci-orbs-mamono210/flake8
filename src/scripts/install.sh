#!/bin/bash
set -eo pipefail

PACKAGES=()
PLUGINS=()

if [ -n "${PARAM_VERSION}" ]; then
  PACKAGES+=("flake8==${PARAM_VERSION}")
else
  PACKAGES+=('flake8')
fi

# Split plugins on shell whitespace without evaluating shell syntax or
# performing pathname expansion. Each item becomes a separate pip
# requirement, so a plugin may carry its own version specifier.
if [ -n "${PARAM_PLUGINS}" ]; then
  read -r -a PLUGINS <<< "${PARAM_PLUGINS}"
  PACKAGES+=("${PLUGINS[@]}")
fi

printf 'Installing:'
printf ' %q' "${PACKAGES[@]}"
printf '\n'

python -m pip install --upgrade "${PACKAGES[@]}"
