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

mci() {
  if [[ -x ./mvnw ]]; then
    ./mvnw clean install
  else
    echo "mvnw was not found in the current directory" >&2
    return 1
  fi
}

mcc() {
  if [[ -x ./mvnw ]]; then
    ./mvnw clean compile
  else
    echo "mvnw was not found in the current directory" >&2
    return 1
  fi
}

if (( $+commands[docker] )); then
  dmi() { docker run -it --entrypoint bash "$1"; }
  dmb() {
    if [[ -z "${2:-}" ]]; then
      docker build -t "$1" .
    else
      docker build -t "$1" -f "$2" .
    fi
  }
  dmd() { docker image rm -f "$1"; }
fi

if [[ -x "$HOME/Library/Android/sdk/platform-tools/adb" ]]; then
  alias adb="$HOME/Library/Android/sdk/platform-tools/adb"
fi
