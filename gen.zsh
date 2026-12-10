# Usage: source gen.zsh <cache-file>
# Writes a command_not_found_handler for the first supported backend into <cache-file>.
# Writes nothing when no backend is installed.

local handler
local file
for file (
  /usr/share/doc/pkgfile/command-not-found.zsh
  /opt/homebrew/Library/Taps/homebrew/homebrew-command-not-found/handler.sh
  /usr/local/Homebrew/Library/Taps/homebrew/homebrew-command-not-found/handler.sh
  ); do
  if [[ -r "$file" ]]; then
    handler="$(< "$file")"
    break
  fi
done

if [[ -z "$handler" ]]; then
  if [[ -x /usr/lib/command-not-found  ]]; then
    handler='command_not_found_handler() {
  /usr/lib/command-not-found -- "$1"
  return $?
}'
  elif [[ -x /usr/share/command-not-found/command-not-found  ]]; then
    handler='command_not_found_handler() {
  /usr/share/command-not-found/command-not-found -- "$1"
  return $?
}'
  elif [[ -x /usr/libexec/pk-command-not-found   ]]; then
    handler='command_not_found_handler() {
  if [[ -S /var/run/dbus/system_bus_socket && -x /usr/libexec/packagekitd ]]; then
    /usr/libexec/pk-command-not-found "$@"
    return $?
  fi
  print -u2 "zsh: command not found: $1"
  return 127
}'
  elif [[ -x /run/current-system/sw/bin/command-not-found   ]]; then
    handler='function command_not_found_handler() {
  /run/current-system/sw/bin/command-not-found "$@"
}'
  elif [[ -x /data/data/com.termux/files/usr/libexec/termux/command-not-found  ]]; then
    handler='function command_not_found_handler() {
  /data/data/com.termux/files/usr/libexec/termux/command-not-found "$1"
}'
  fi
fi

if [[ -n "$handler" ]]; then
  print -r -- "$handler" >| "$1.$$" && command mv -f -- "$1.$$" "$1"
fi
