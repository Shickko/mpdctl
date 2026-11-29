if [ ! -f "./mpdctl.sh" ]; then
  echo "[[MPDCTL >> controller lost"
  exit 1
fi

if ! command -v mpc &> /dev/null; then
  echo "[[MPDCTL >> dependency {mpc} Lost"
  exit 1
fi

ARGS=$(getopt --options i:,h --longoptions interval:,help -- "$@")
INTERVAL=30

case $1 in
  -i | --interval)
    if [ -z "$2" ]; then
      echo "[[MPDCTL >> no given arg"
      exit 1
    fi
    INTERVAL=$2
    shift 2
    ;;
  -h | --help)
    echo -e "Usage:\n\tbash scheduler.sh [options]\n\tDefault Interval=30[s]\n"
    echo -e "Options:\n\t--interval <int>\tExecute Scheduler with Custom Time Interval in Seconds"
    echo -e "\t-i <int>\t\tExecute Scheduler with Custom Time Interval in Seconds"
    exit 0
    ;;
  *)
    ;;
esac

if [[ ! "$INTERVAL" =~ ^[0-9]+$ ]] || [ "$INTERVAL" -lt 1 ]; then
  echo "[[MPDCTL >> interval must be a positive integer (sec)"
  exit 1
fi

echo "[[MPDCTL >> starting scheduler with internal=$INTERVAL"
while true; do
  bash ./mpdctl.sh
  sleep "$INTERVAL"
done

# watch -n "$INTERVAL" bash ./mpdctl.sh # cannot dump all output >> archived.

