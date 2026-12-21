#!/usr/bin/env bash

check_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    printf '[PASS] %s (%s)\n' "$command_name" "$(command -v "$command_name")"
    return 0
  fi
  printf '[FAIL] %s is not available\n' "$command_name"
  return 1
}

check_optional_command() {
  local command_name="$1"
  if command -v "$command_name" >/dev/null 2>&1; then
    printf '[PASS] optional %s (%s)\n' "$command_name" "$(command -v "$command_name")"
  else
    printf '[WARN] optional %s is not installed\n' "$command_name"
  fi
}
