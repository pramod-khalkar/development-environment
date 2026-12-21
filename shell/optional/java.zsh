if (( $+commands[java] )); then
  if [[ -x /usr/libexec/java_home ]]; then
    export JAVA_HOME="$(/usr/libexec/java_home 2>/dev/null)"
  elif (( $+commands[readlink] )); then
    java_bin="$(command -v java)"
    java_real="$(readlink -f "$java_bin" 2>/dev/null || printf '%s' "$java_bin")"
    export JAVA_HOME="${java_real%/bin/java}"
    unset java_bin java_real
  fi
fi
