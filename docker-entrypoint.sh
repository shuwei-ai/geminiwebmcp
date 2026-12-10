#!/bin/sh
set -eu

# 权限档位：GB_PROFILE=standard(默认) | readonly | power | 留空(沿用 gateway.env)
PROFILE_FLAG=""
case "${GB_PROFILE-standard}" in
  power)    PROFILE_FLAG="--allow-shell" ;;
  readonly) PROFILE_FLAG="--read-only" ;;
  standard) PROFILE_FLAG="--standard" ;;
  "")       PROFILE_FLAG="" ;;
  *) echo "[ERROR] GB_PROFILE 只能是 standard / readonly / power 或留空" >&2; exit 2 ;;
esac

mkdir -p "${LAGK_HOME}" "${GB_WORKSPACE:-/workspace}"

# shellcheck disable=SC2086
exec gembridge up --workspace "${GB_WORKSPACE:-/workspace}" --tunnel none ${PROFILE_FLAG} "$@"
