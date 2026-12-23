#!/usr/bin/env bats

@test "installer help is available" {
  run ./install.sh --help
  [ "$status" -eq 0 ]
  [[ "$output" == *"Usage:"* ]]
}

@test "installer rejects unsupported future features" {
  run ./install.sh --with-containers
  [ "$status" -ne 0 ]
  [[ "$output" == *"reserved for a future release"* ]]
}
