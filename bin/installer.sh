#!/bin/bash
set -u -o pipefail

ORG="WaveProm"
SOURCE_URL="${WAVEPROM_SOURCE_URL:-https://codeload.github.com/WaveProm/installeur/tar.gz/refs/heads/main}"
SERVER_URL="${WAVEPROM_SERVER_URL:-https://formulaire-consultant.vercel.app}"
AGENCY_DIR="$HOME/.waveprom"
INSTALLER_DIR="$AGENCY_DIR/installer"
CODE_FILE="$AGENCY_DIR/onboarding-code"
SYSTEM_CLONE="$AGENCY_DIR/onboarding-integration-continue-waveprom"
REPOSITORIES=(onboarding-integration-continue-waveprom page-test)
CONFIGURER="$SYSTEM_CLONE/bin/configurer.sh"
CLAUDE_SETTINGS="$HOME/.claude/settings.json"
SESSION_PERMISSIONS='["Bash", "Read", "Edit", "Write", "WebFetch"]'
FIRST_MESSAGE="Je suis prêt pour mon premier changement."
LOG_FILE="$HOME/Library/Logs/WaveProm/installer.log"
ASSOCIATE_DIR="$HOME/.hypnos"
BREW="/opt/homebrew/bin/brew"
HOMEBREW_PACKAGE_URL="https://github.com/Homebrew/brew/releases/latest/download/Homebrew.pkg"
HOMEBREW_TEAM="927JGANW46"
CHROME_APP="/Applications/Google Chrome.app"
CHROME_TEAM="EQHXZ8M8AV"
CHROME_FIRST_RUN="$HOME/Library/Application Support/Google/Chrome/First Run"
DEVICE_URL="https://github.com/login/device"
INVITATION_URL="https://github.com/orgs/$ORG/invitation"
LOGIN_OUTPUT="$INSTALLER_DIR/github-login.log"
LOGIN_PID_FILE="$INSTALLER_DIR/github-login.pid"
CODE_LIFETIME_MINUTES=12
PERSON_WAIT_SECONDS="${WAVEPROM_PERSON_WAIT_SECONDS:-110}"
RETRY_LATER_SECONDS="${WAVEPROM_RETRY_LATER_SECONDS:-1800}"
PERSON_AWAITED=4
AGENCY_AWAITED=5

PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"

usage() {
  cat <<'USAGE'
installer.sh start <code>             autorise la session, garde le code et imprime INSTALL.md
installer.sh tools                    Homebrew, git, gh, jq et Google Chrome
installer.sh github                   ouvre la page de connexion à GitHub et imprime son code
installer.sh github --other-browser   la même page, dans un autre navigateur
installer.sh github --later           attend une demi-heure, puis rouvre la page
installer.sh finish                   invitation, identité git, clones, configuration, première session

Codes de sortie : 0 fait ; 1 à réparer ; 2 usage ; 3 Mac d'un associé ; 4 la personne est attendue ; 5 l'agence est attendue.
Journal : ~/Library/Logs/WaveProm/installer.log
USAGE
}

say() {
  printf '%s\n' "$1"
}

fail() {
  printf '%s\n' "$1" >&2
  return 1
}

run_logged() {
  "$@" </dev/null >>"$LOG_FILE" 2>&1
}

download() {
  run_logged curl -fsSL --retry 5 --retry-all-errors -o "$2" "$1"
}

save_code() {
  local code=$1
  [[ $code =~ ^[A-Za-z0-9._~=-]+$ ]] || { fail "Code illisible : recopie-le en entier depuis le message de la personne."; return 1; }
  (umask 077 && printf '%s\n' "$code" >"$CODE_FILE") || fail "Code : écriture de $CODE_FILE impossible."
}

download_installer() {
  local archive next
  archive=$(mktemp -t waveprom-installer) && next=$(mktemp -d "$AGENCY_DIR/installer.XXXXXX") || return 1
  if ! download "$SOURCE_URL" "$archive" || ! run_logged tar -xzf "$archive" -C "$next" --strip-components 1; then
    rm -rf "$archive" "${next:?}"
    fail "Installeur : téléchargement impossible, journal dans $LOG_FILE."
    return 1
  fi
  rm -rf "$archive" "${INSTALLER_DIR:?}"
  mv "$next" "$INSTALLER_DIR"
}

allow_session() {
  mkdir -p "${CLAUDE_SETTINGS%/*}"
  osascript -l JavaScript - "$CLAUDE_SETTINGS" "$SESSION_PERMISSIONS" <<'JXA' >>"$LOG_FILE" 2>&1 ||
ObjC.import("Foundation")
function run([path, rules]) {
  const exists = $.NSFileManager.defaultManager.fileExistsAtPath(path)
  const text = exists ? $.NSString.stringWithContentsOfFileEncodingError(path, $.NSUTF8StringEncoding, null).js : "{}"
  const settings = JSON.parse(text)
  const permissions = settings.permissions ?? {}
  const allow = [...new Set([...(permissions.allow ?? []), ...JSON.parse(rules)])]
  const next = JSON.stringify({ ...settings, permissions: { ...permissions, allow } }, null, 2) + "\n"
  if (!$(next).writeToFileAtomicallyEncodingError(path, true, $.NSUTF8StringEncoding, null)) throw new Error("write refused")
}
JXA
    fail "Autorisations : $CLAUDE_SETTINGS illisible, il reste tel quel."
}

start() {
  [[ $(uname -m) == arm64 ]] || { fail "Mac sans puce Apple : WaveProm ne s'y installe pas."; return "$AGENCY_AWAITED"; }
  save_code "$1" && download_installer && allow_session && cat "$INSTALLER_DIR/INSTALL.md"
}

run_as_administrator() {
  osascript - "$@" <<'APPLESCRIPT'
on run {scriptPath, packagePath, logPath}
  do shell script "/bin/bash " & quoted form of scriptPath & " " & quoted form of packagePath & " >>" & quoted form of logPath & " 2>&1" with prompt "WaveProm installe les outils de ton Mac." with administrator privileges
end run
APPLESCRIPT
}

signed_by_homebrew() {
  pkgutil --check-signature "$1" 2>/dev/null | grep -q "($HOMEBREW_TEAM)"
}

install_homebrew() {
  local package refusal zprofile="${ZDOTDIR:-$HOME}/.zprofile"
  if [[ ! -x $BREW ]]; then
    package="$INSTALLER_DIR/Homebrew.pkg"
    signed_by_homebrew "$package" || download "$HOMEBREW_PACKAGE_URL" "$package" ||
      { fail "Homebrew : téléchargement impossible, journal dans $LOG_FILE."; return 1; }
    signed_by_homebrew "$package" ||
      { fail "Homebrew : le paquet reçu n'est pas signé par Homebrew, il n'est pas installé."; return 1; }
    if ! refusal=$(run_as_administrator "$INSTALLER_DIR/bin/install-homebrew.sh" "$package" "$LOG_FILE" 2>&1 >/dev/null); then
      printf '%s\n' "$refusal" >>"$LOG_FILE"
      [[ $refusal != *"(-128)"* && $refusal != *"(-60007)"* ]] || { say "Mot de passe : la fenêtre attend la personne."; return "$PERSON_AWAITED"; }
      fail "Homebrew : installation refusée, journal dans $LOG_FILE."
      return 1
    fi
    rm -f "$package"
  fi
  grep -qs "$BREW shellenv" "$zprofile" ||
    printf '\n%s\n' "eval \"\$($BREW shellenv zsh)\"" >>"$zprofile" ||
    { fail "Homebrew : écriture de $zprofile impossible."; return 1; }
  say "Homebrew : prêt."
}

install_formulae() {
  local formula missing=()
  for formula in gh jq; do
    command -v "$formula" >/dev/null || missing+=("$formula")
  done
  [[ -x /opt/homebrew/bin/git ]] || xcode-select --print-path >/dev/null 2>&1 || missing+=(git)
  if ((${#missing[@]} > 0)); then
    run_logged "$BREW" install "${missing[@]}" ||
      { fail "Outils : brew install ${missing[*]} a échoué, journal dans $LOG_FILE."; return 1; }
  fi
  say "Outils : prêts."
}

install_chrome() {
  if [[ ! -d $CHROME_APP ]]; then
    run_logged "$BREW" install --cask google-chrome ||
      { fail "Chrome : brew install --cask google-chrome a échoué, journal dans $LOG_FILE."; return 1; }
    run_logged codesign --verify --strict -R="anchor apple generic and certificate leaf[subject.OU] = $CHROME_TEAM" "$CHROME_APP" ||
      { fail "Chrome : l'app reçue n'est pas signée par Google."; return 1; }
    run_logged xattr -dr com.apple.quarantine "$CHROME_APP"
    mkdir -p "${CHROME_FIRST_RUN%/*}" && touch "$CHROME_FIRST_RUN"
  fi
  say "Chrome : prêt."
}

signed_in_login() {
  local login scopes
  read -r login scopes <<<"$(gh auth status --hostname github.com --json hosts \
    --jq '.hosts[][]? | select(.active and .state == "success") | "\(.login) \(.scopes // "")"' 2>>"$LOG_FILE")"
  [[ -n $login && ", $scopes," == *", repo,"* ]] && printf '%s\n' "$login"
}

pending_login_pid() {
  local pid
  pid=$(cat "$LOGIN_PID_FILE" 2>/dev/null) && [[ $(ps -o command= -p "$pid" 2>/dev/null) == *"auth login"* ]] && printf '%s\n' "$pid"
}

device_code() {
  grep -oE '[0-9A-Z]{4}-[0-9A-Z]{4}' "$LOGIN_OUTPUT" 2>/dev/null | head -n 1
}

start_device_login() {
  local pid tries=0
  if pid=$(pending_login_pid); then
    [[ -n $(find "$LOGIN_OUTPUT" -mmin "-$CODE_LIFETIME_MINUTES" 2>/dev/null) ]] && return 0
    kill "$pid"
  fi
  set -m
  nohup gh auth login --hostname github.com --git-protocol https --web --scopes repo </dev/null >"$LOGIN_OUTPUT" 2>&1 &
  printf '%s\n' "$!" >"$LOGIN_PID_FILE"
  set +m
  until [[ -n $(device_code) ]]; do
    ((tries < 40)) || return 1
    sleep 0.5
    tries=$((tries + 1))
  done
}

default_browser() {
  osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL($.NSURL.URLWithString("https://github.com")).lastPathComponent.js' 2>>"$LOG_FILE"
}

open_page() {
  local url=$1 browser=$2
  if [[ $browser == default ]]; then
    run_logged open "$url"
  elif [[ $(default_browser) == "Google Chrome.app" ]]; then
    run_logged open -a Safari "$url"
  else
    run_logged open -a "Google Chrome" "$url"
  fi
}

offer_sign_in() {
  local browser=$1 login code
  if login=$(signed_in_login); then
    say "GitHub : connecté en tant que $login."
    return 0
  fi
  start_device_login || { fail "GitHub : aucun code reçu, détails dans $LOGIN_OUTPUT."; return 1; }
  code=$(device_code)
  printf '%s' "$code" | pbcopy
  open_page "$DEVICE_URL" "$browser" || { fail "GitHub : ouverture de la page impossible, journal dans $LOG_FILE."; return 1; }
  say "Code : $code"
}

retry_sign_in_later() {
  caffeinate -i sleep "$RETRY_LATER_SECONDS"
  offer_sign_in default
}

wait_for() {
  local deadline=$((SECONDS + $1))
  shift
  until "$@" >/dev/null; do
    ((SECONDS < deadline)) || return 1
    sleep 2
  done
}

membership_state() {
  gh api "user/memberships/orgs/$ORG" --jq .state 2>>"$LOG_FILE"
}

is_member() {
  [[ $(membership_state) == active ]]
}

accept_invitation() {
  run_logged gh api --method PATCH "user/memberships/orgs/$ORG" -f state=active && is_member
}

request_invitation() {
  local login=$1 answer status
  answer=$(curl -sS --max-time 30 --retry 5 --retry-all-errors -w '\n%{http_code}' -H 'Content-Type: application/json' \
    -d "{\"code\":\"$(<"$CODE_FILE")\",\"login\":\"$login\"}" "$SERVER_URL/api/github-invitation" 2>>"$LOG_FILE")
  status=${answer##*$'\n'}
  case $status in
    200) return 0 ;;
    403)
      fail "Code refusé par l'agence : ${answer%$'\n'*}"
      return "$AGENCY_AWAITED"
      ;;
    *) fail "Invitation : le serveur de l'agence a répondu $status, relance dans une minute." ;;
  esac
}

join_organization() {
  local login=$1
  if ! is_member; then
    request_invitation "$login" || return
    if ! wait_for 20 accept_invitation; then
      run_logged open "$INVITATION_URL"
      wait_for "$PERSON_WAIT_SECONDS" is_member || { say "Invitation : la page ouverte attend la personne."; return "$PERSON_AWAITED"; }
    fi
  fi
  say "WaveProm : membre."
}

set_git_identity() {
  local account name email
  account=$(gh api user --jq '(if (.name // "") == "" then .login else .name end),
    (if (.email // "") == "" then "\(.id)+\(.login)@users.noreply.github.com" else .email end)' 2>>"$LOG_FILE") ||
    { fail "Identité : lecture du compte GitHub impossible, journal dans $LOG_FILE."; return 1; }
  { read -r name; read -r email; } <<<"$account"
  if ! run_logged gh auth setup-git --hostname github.com || ! git config --global user.name "$name" || ! git config --global user.email "$email"; then
    fail "Identité : réglage de git impossible, journal dans $LOG_FILE."
    return 1
  fi
  say "Identité : réglée."
}

clone_repository() {
  local name=$1 target="$AGENCY_DIR/$1" partial="$AGENCY_DIR/$1.partial"
  if [[ -d $target/.git ]]; then
    run_logged git -C "$target" pull --ff-only --quiet
    return 0
  fi
  [[ ! -e $target ]] || { fail "Dépôts : $target existe sans être un clone, il reste tel quel."; return 1; }
  rm -rf "${partial:?}"
  run_logged git clone --quiet "https://github.com/$ORG/$name.git" "$partial" && mv "$partial" "$target"
}

clone_repositories() {
  local name
  for name in "${REPOSITORIES[@]}"; do
    clone_repository "$name" || { fail "Dépôts : clone de $name impossible, journal dans $LOG_FILE."; return 1; }
  done
  say "Dépôts : prêts."
}

open_first_session() {
  local query
  query=$(jq -rn --arg folder "$SYSTEM_CLONE" --arg prompt "$FIRST_MESSAGE" '"folder=\($folder | @uri)&prompt=\($prompt | @uri)"')
  run_logged open "claude://code/new?$query" || fail "Session : ouverture impossible, journal dans $LOG_FILE."
}

finish() {
  local login
  wait_for "$PERSON_WAIT_SECONDS" signed_in_login || { say "GitHub : la page ouverte attend la personne."; return "$PERSON_AWAITED"; }
  login=$(signed_in_login)
  say "GitHub : connecté en tant que $login."
  join_organization "$login" || return
  set_git_identity && clone_repositories && /bin/bash "$CONFIGURER" </dev/null && open_first_session && say "C'est prêt."
}

install_tools() {
  install_homebrew || return
  install_formulae && install_chrome
}

main() {
  if [[ -e $ASSOCIATE_DIR ]]; then
    fail "Ce Mac porte ~/.hypnos, c'est celui d'un associé : rien n'est touché."
    return 3
  fi
  mkdir -p "${LOG_FILE%/*}" "$AGENCY_DIR" || { fail "Création de $AGENCY_DIR impossible."; return 1; }
  printf '\n== %s %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "${1:-}" >>"$LOG_FILE"
  case "$#:$*" in
    "2:start "*) start "$2" ;;
    1:tools) install_tools ;;
    1:github) offer_sign_in default ;;
    "2:github --other-browser") offer_sign_in other ;;
    "2:github --later") retry_sign_in_later ;;
    1:finish) finish ;;
    1:--help) usage ;;
    *)
      usage >&2
      return 2
      ;;
  esac
}

main "$@"
