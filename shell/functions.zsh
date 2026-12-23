# Serve a directory over HTTP on port 8000.
servefilesAt() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: servefilesAt [DIRECTORY]"
      echo "Serves DIRECTORY on port 8000; defaults to the current directory."
      echo "Stop the server with Ctrl+C."
      return 0
      ;;
  esac

  if ! (( $+commands[python3] )); then
    echo "python3 is required to serve files" >&2
    return 1
  fi

  python3 -m http.server 8000 --directory "${1:-.}"
}

# Change to the user's standard Downloads directory.
download() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: download"
      echo "Changes to the user's Downloads directory."
      return 0
      ;;
  esac

  local directory

  # macOS, Linux, and WSL commonly use one of these case-sensitive paths.
  for directory in "$HOME/Downloads" "$HOME/downloads"; do
    if [[ -d "$directory" ]]; then
      cd "$directory" || return 1
      return 0
    fi
  done

  echo "Downloads directory was not found under $HOME" >&2
  return 1
}

# Detect the local IP address and copy it using the available clipboard tool.
copyip() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: copyip"
      echo "Detects the local IP address and copies it to the clipboard."
      return 0
      ;;
  esac

  local address=""
  local interface=""

  # macOS discovers the active interface through the default route.
  if [[ "$OSTYPE" == darwin* ]]; then
    if (( $+commands[route] )) && (( $+commands[ipconfig] )); then
      interface="$(route -n get default 2>/dev/null | awk '/interface:/{print $2; exit}')"
      [[ -n "$interface" ]] && address="$(ipconfig getifaddr "$interface" 2>/dev/null)"
    fi
  # Linux and WSL expose the preferred local address through `ip route`.
  elif (( $+commands[ip] )); then
    address="$(ip -4 route get 1.1.1.1 2>/dev/null | awk '{for (i = 1; i <= NF; i++) if ($i == "src") {print $(i + 1); exit}}')"
  fi

  if [[ -z "$address" ]] && (( $+commands[hostname] )); then
    address="$(hostname -I 2>/dev/null | awk '{print $1}')"
  fi

  if [[ -z "$address" ]]; then
    echo "Could not determine the local IP address" >&2
    return 1
  fi

  # Use the first available clipboard integration for the current platform.
  if (( $+commands[pbcopy] )); then
    printf '%s' "$address" | pbcopy
  elif (( $+commands[wl-copy] )); then
    printf '%s' "$address" | wl-copy
  elif (( $+commands[xclip] )); then
    printf '%s' "$address" | xclip -selection clipboard
  elif (( $+commands[xsel] )); then
    printf '%s' "$address" | xsel --clipboard --input
  elif (( $+commands[clip.exe] )); then
    printf '%s' "$address" | clip.exe
  else
    echo "Local IP: $address"
    echo "No clipboard utility found; install wl-copy, xclip, or xsel." >&2
    return 1
  fi
}

# Open IntelliJ IDEA using the platform's available launcher.
idea() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: idea [PATH ...]"
      echo "Opens IntelliJ IDEA using the available platform launcher."
      return 0
      ;;
  esac

  # IntelliJ is an application on macOS but usually a command on Linux/WSL.
  if [[ "$OSTYPE" == darwin* ]] && [[ -d "/Applications/IntelliJ IDEA.app" ]]; then
    open -a "IntelliJ IDEA" "$@"
  elif (( $+commands[idea] )); then
    command idea "$@"
  elif (( $+commands[idea.exe] )); then
    command idea.exe "$@"
  elif [[ -x "/opt/idea/bin/idea.sh" ]]; then
    "/opt/idea/bin/idea.sh" "$@"
  else
    echo "IntelliJ IDEA was not found" >&2
    return 1
  fi
}

# Create an adb alias when Android SDK tools are available.
configure_adb() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: configure_adb"
      echo "Creates an adb alias when Android SDK tools are available."
      return 0
      ;;
  esac

  local candidate

  # Prefer an Android SDK already exposed through PATH or WSL.
  if (( $+commands[adb] )); then
    return
  fi

  (( $+aliases[adb] )) && return

  if (( $+commands[adb.exe] )); then
    alias adb='adb.exe'
    return
  fi

  # Check common SDK locations without creating an alias for a missing tool.
  for candidate in \
    "${ANDROID_HOME:-}/platform-tools/adb" \
    "${ANDROID_SDK_ROOT:-}/platform-tools/adb" \
    "$HOME/Library/Android/sdk/platform-tools/adb" \
    "$HOME/Android/Sdk/platform-tools/adb" \
    "$HOME/android-sdk/platform-tools/adb"; do
    if [[ -n "$candidate" && -x "$candidate" ]]; then
      alias adb="$candidate"
      return
    fi
  done
}

configure_adb

# Run Maven through the project wrapper or the system Maven executable.
_maven() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: _maven MAVEN_ARGUMENTS ..."
      echo "Runs Maven through ./mvnw or the system mvn executable."
      return 0
      ;;
  esac

  if [[ -x ./mvnw ]]; then
    ./mvnw "$@"
  elif (( $+commands[mvn] )); then
    mvn "$@"
  else
    echo "Neither ./mvnw nor mvn was found in the current directory or PATH" >&2
    return 1
  fi
}

# Run Maven clean install.
mci() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: mci"
      echo "Runs Maven clean install."
      return 0
      ;;
  esac

  _maven clean install
}

# Run Maven clean compile.
mcc() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: mcc"
      echo "Runs Maven clean compile."
      return 0
      ;;
  esac

  _maven clean compile
}

# Run Maven clean.
mc() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: mc"
      echo "Runs Maven clean."
      return 0
      ;;
  esac

  _maven clean
}

# Run Maven clean package.
mcp() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: mcp"
      echo "Runs Maven clean package."
      return 0
      ;;
  esac

  _maven clean package
}

# Display the Maven dependency tree.
mdt() {
  case "${1:-}" in
    -h|--help)
      echo "Usage: mdt"
      echo "Displays the Maven dependency tree."
      return 0
      ;;
  esac

  _maven dependency:tree
}

if (( $+commands[docker] )); then
  # Open a temporary shell in an image and remove its container on exit.
  dmi() {
    case "${1:-}" in
      -h|--help)
        echo "Usage: dmi IMAGE_NAME"
        echo "Opens a temporary shell and removes the container on exit."
        return 0
        ;;
    esac

    if [[ -z "${1:-}" ]]; then
      echo "Usage: dmi IMAGE_NAME" >&2
      return 1
    fi

    # --rm removes the temporary container when the interactive shell exits.
    docker run --rm -it --entrypoint bash "$1"
  }
  # Build a Docker image using the current directory as build context.
  dmb() {
    case "${1:-}" in
      -h|--help)
        echo "Usage: dmb IMAGE_NAME [DOCKERFILE]"
        echo "Builds a Docker image from the current directory."
        return 0
        ;;
    esac

    if [[ -z "${2:-}" ]]; then
      docker build -t "$1" .
    else
      docker build -t "$1" -f "$2" .
    fi
  }
  # Force-remove a Docker image.
  dmd() {
    case "${1:-}" in
      -h|--help)
        echo "Usage: dmd IMAGE_NAME"
        echo "Force-removes a Docker image."
        return 0
        ;;
    esac

    if [[ -z "${1:-}" ]]; then
      echo "Usage: dmd IMAGE_NAME" >&2
      return 1
    fi

    docker image rm -f "$1"
  }
fi

