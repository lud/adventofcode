play:
  mix aoc.create | rg '\.ex' | rg -v Compiling | xargs code
  mix aoc.fetch_puzzle
  code "$(mix aoc.url | rg https | sed -E 's#.*/([0-9]+)/day/([0-9]+)$#\1 \2#' | xargs printf 'priv/input/%s/day-%02d.inp')"
  mix format
  nohup firefox $(mix aoc.url | rg "https") >/dev/null 2>&1 &
  echo 'Good Luck :)'

benchmark *args:
  mix aoc.run -b {{args}}

_gentest part *args:
  #!/usr/bin/env bash
  set -euo pipefail
  url=$(mix aoc.url {{args}} | grep https)
  year=$(sed -E 's#.*/([0-9]+)/day/[0-9]+$#\1#' <<< "$url")
  day=$(printf "%02d" "$(sed -E 's#.*/day/([0-9]+)$#\1#' <<< "$url")")
  puzzle=priv/puzzles/$year/day-$day.md
  tests=test/$year/day${day}_test.exs
  claude "Year $year, day $day, part {{part}}. Puzzle description: $puzzle. Solution file: lib/solutions/$year/day$day.ex. Test file: $tests." \
    --append-system-prompt-file prompts/gentest.md \
    --tools "Read,Edit,Bash" \
    --permission-mode acceptEdits
  if [ -f "$tests" ]; then mix format "$tests"; fi

gentest-p1 *args: (_gentest "1" args)

gentest-p2 *args: (_gentest "2" args)

repo:
  nohup firefox https://github.com/lud/adventofcode/ >/dev/null 2>&1 &