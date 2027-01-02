#!/usr/bin/env bash
# Runs the extension against a stub of the gitdebt API.
set -euo pipefail
cd "$(dirname "$0")/.."
stub=$(mktemp -d)
trap 'rm -rf "$stub"' EXIT

cat > "$stub/curl" <<'STUB'
#!/usr/bin/env bash
url=${!#}
case $url in
  */small/repo/stars.csv) printf 'date,total,delta\n2024-01-01,10,10\n2024-06-01,600,590\n2025-01-01,1234,634\n\n200' ;;
  */small/repo/stars.json\?interval=month\&from=2024-06-01) printf '{"complete":true,"from":"2024-06-01"}\n200' ;;
  */small/repo/stars.json\?interval=day) printf '{"complete":true,"series":[]}\n200' ;;
  */small/repo/health.json) printf '{"commits_previous_window":90,"commits_window":40,"contributors":3,"last_commit_day":"2025-01-02","stars":1234,"total_commits":900,"window_days":90}\n200' ;;
  */late/repo/stars.csv) printf 'date,total,delta\n2024-01-01,10,10\n2024-06-01,2600,2590\n200' ;;
  */late/repo/stars.json*) printf '{"complete":true}\n200' ;;
  */late/repo/health.json) printf '{"ready":false,"retry_after":24}\n202' ;;
  */queued/repo/stars.csv) printf 'date,total,delta\n2024-01-01,10,10\n200' ;;
  */queued/repo/health.json) printf '{"ready":false,"retry_after":600}\n202' ;;
  */soon/repo/stars.csv) printf 'date,total,delta\n2024-01-01,10,10\n200' ;;
  */soon/repo/health.json)
    if [ -e "$0.asked" ]; then
      printf '{"commits_window":7,"stars":10,"total_commits":9,"window_days":90}\n200'
    else
      touch "$0.asked"
      printf '{"ready":false,"retry_after":2}\n202'
    fi ;;
  */unread/repo/*) printf '{"ready":false,"complete":false,"retry_after":30}\n202' ;;
  */no/repo/*) printf 'gone\n404' ;;
  */busy/repo/*) printf 'slow\n429' ;;
  *) printf 'unexpected %s\n500' "$url" ;;
esac
STUB
cat > "$stub/sleep" <<'STUB'
#!/bin/sh
echo "sleep $1" >> "$0.log"
STUB
chmod +x "$stub/curl" "$stub/sleep"
export PATH="$stub:$PATH"

fails=0
check() { # check NAME EXIT PATTERN ARGS...
  local name=$1 want=$2 pattern=$3 out code=0
  shift 3
  out=$(./gh-gitdebt "$@" 2>&1) || code=$?
  if [ "$code" = "$want" ] && grep -qE -- "$pattern" <<<"$out"; then
    echo "ok   $name"
  else
    echo "FAIL $name (exit $code, wanted $want)"
    echo "$out"
    fails=$((fails + 1))
  fi
}

check "chart and facts" 0 'Stars +1,234' small/repo
check "chart draws the last day" 0 '2024-01-01 +2025-01-01' small/repo
check "a slower window is not compared" 0 'Commits +40 in the last 90 days$' small/repo
check "URL form" 0 '^small/repo$' https://github.com/small/repo.git
check "json" 0 '^\{"repo":"small/repo","stars":\{.*\},"health":\{.*\}\}$' small/repo --json
check "json from a day" 0 '"from":"2024-06-01"' small/repo --json --interval month --from 2024-06-01
check "from needs a day" 2 'needs a day' small/repo --json --from
check "interval has four values" 2 'needs day, week' small/repo --json --interval hour
check "waits for the analysis" 0 'Commits +7 in the last 90 days' soon/repo
if [ "$(cat "$stub/sleep.log")" = "sleep 2" ]; then
  echo "ok   waits as long as the API asks"
else
  echo "FAIL waits as long as the API asks"
  fails=$((fails + 1))
fi
: > "$stub/sleep.log"
check "stars of a repository in a long queue" 0 'Stars +10$' queued/repo
if [ -s "$stub/sleep.log" ]; then
  echo "FAIL does not wait for an answer that comes too late"
  fails=$((fails + 1))
else
  echo "ok   does not wait for an answer that comes too late"
fi
check "stars without a finished analysis" 0 'Stars +2,600' late/repo
check "json without a finished analysis" 0 '"health":null' late/repo --json
check "no stars yet" 3 'did not give the stars of unread/repo yet' unread/repo
check "not public" 1 'no public repository no/repo' no/repo
check "rate limit" 1 'too many requests' busy/repo
check "bad name" 2 'is not OWNER/REPO' 'a b/c'
check "bad flag" 2 'no flag --nope' --nope
check "bad command" 2 'no command chart' chart small/repo
check "readme block" 0 'gitdebt.com/small/repo\?ref=readme' readme small/repo
check "help" 0 'FOR AGENTS' --help
check "instructions" 0 'Exit code 3' instructions
[ "$fails" -eq 0 ]
