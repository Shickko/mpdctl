HOST="localhost"
PASS=
PORT="6600"
MPCARGS=(--host="${PASS:+$PASS@}$HOST" --port="$PORT")
PLAYLISTS=()
declare -A SCHEDULES

log()  { echo "[[MPDCTL >> $*"; }
mpcc() { mpc "${MPCARGS[@]}" "$@"; }

schedule_init() {
  SCHEDULES["6:45"]="A"
  SCHEDULES["9:00"]="B"
  SCHEDULES["14:00"]="C"
  SCHEDULES["20:00"]="D"
  log "time schedule initialized"
}

clearm() { log "current Playlist: clear"; mpcc -q clear; }
playm()  { log "stream started";          mpcc -q play;  }

plfetchm() {
  mapfile -t PLAYLISTS < <(mpcc lsplaylists)
}

plexists() {
  [ -n "$1" ] && printf '%s\n' "${PLAYLISTS[@]}" | grep -qxF -- "$1"
}

plloadm() {
  if ! plexists "$1"; then
    log "cannot find '$1' in playlists"
    return 1
  fi
  log "loading playlist: $1"
  mpcc -q load "$1"
}

plloaded() {
  [ "$(mpcc playlist)" = "$(mpcc playlist "$1")" ]
}

tomin() {
  local h m
  IFS=: read -r h m <<< "$1"
  echo $(( 10#$h * 60 + 10#$m ))
}

tdfetch() {
  local h m
  read -r h m < <(date +'%H %M')
  NOW=$(( 10#$h * 60 + 10#$m ))
}

get_active() {
  local k t best="" best_t=-1 last="" last_t=-1
  for k in "${!SCHEDULES[@]}"; do
    t=$(tomin "$k")
    (( t > last_t )) && { last_t=$t; last=$k; }
    (( t <= NOW && t > best_t )) && { best_t=$t; best=$k; }
  done
  echo "${best:-$last}"
}

mpdctl() {
  tdfetch
  plfetchm

  local slot pl
  slot=$(get_active)
  pl=${SCHEDULES[$slot]}

  plexists "$pl" || { log "cannot find '$pl' in playlists"; return 1; }

  if plloaded "$pl"; then
    return 0
  fi

  clearm
  plloadm "$pl" && playm
}

schedule_init
mpdctl
