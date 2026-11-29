# Simple MPD Scheduler
simple time scheduler for musicplayerdaemon playback in bash shell script <br>
this automated script requires `mpc` as the controller >> https://github.com/MusicPlayerDaemon/mpc <br>

## Configuration [mpdctl.sh]
since configs are *currently* hardcoded written within `mpdctl.sh`,
host & playlists shall be *currently* directly edited inside `mpdctl.sh`. <br>

```bash
$ vim mpdctl.sh
# mpdctl.sh
HOST=       #MPD Host to listen from
PASS=       #MPD Password [EMPTY IF NULL]
PORT=       #MPD Port
#...
schedule_init() {
    SCHEDULES["HH:MM"]="MYPLAYLIST_1"
    SCHEDULES["HH:MM"]="MYPLAYLIST_2"
    #...
}
```

within schedule_init, time shall be in 24-hour ["HH:MM"] format, 
and playlist name shall be exact as it appears in `mpc [OPTIONS] lsplaylists`. <br>

each playlist plays from its time ["HH:MM"] until the next slot starts, checked
every `$INTERVAL` seconds set from `scheduler.sh`, 
though reloading would be skipped as if the right playlist is already loaded.

## Usage
```bash
$ bash scheduler.sh                   # starts the scheduler with default interval=30   [s]
$ bash scheduler.sh --interval <int>  # starts the scheduler with custom interval=<int> [s]
```

to keep it running in the background:

```bash
nohup bash scheduler.sh > scheduler.log 2>&1 &
```

stop it with `Ctrl+C`, or `pkill -f scheduler.sh` then.
