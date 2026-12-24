# Java may have been installed while this Zsh process was already running.
rehash 2>/dev/null || true

if (( $+commands[java] )); then
  java_version=""
  java_version_file="$HOME/.local/state/pramod-khalkar-dev-tools/java-version"
  if [[ -r "$java_version_file" ]]; then
    read -r java_version < "$java_version_file"
  fi

  if [[ -x /usr/libexec/java_home ]]; then
    if [[ -n "$java_version" ]]; then
      java_home_path="$(/usr/libexec/java_home -v "$java_version" 2>/dev/null || true)"
      if [[ -n "$java_home_path" ]]; then
        export JAVA_HOME="$java_home_path"
      else
        export JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"
      fi
    else
      export JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"
    fi
  elif (( $+commands[readlink] )); then
    java_bin=""
    if [[ -n "$java_version" ]] && (( $+commands[update-alternatives] )); then
      java_bin="$(update-alternatives --list java 2>/dev/null |
        grep -E "/java-${java_version}([^0-9]|[^/]*/bin/java$)" | head -n 1)"
    fi
    java_bin="${java_bin:-$(command -v java)}"
    java_real="$(readlink -f "$java_bin" 2>/dev/null || printf '%s' "$java_bin")"
    if [[ "$java_real" == */bin/java ]]; then
      export JAVA_HOME="${java_real%/bin/java}"
    fi
  fi
  unset java_bin java_real java_home_path java_version java_version_file
fi
