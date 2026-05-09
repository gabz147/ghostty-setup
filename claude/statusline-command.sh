#!/bin/sh
input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // "Claude"')
has_msgs=$(echo "$input" | jq -r 'if .context_window.current_usage != null then "yes" else "no" end')
total_in=$(echo "$input" | jq -r '.context_window.total_input_tokens // 0')
total_out=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
ctx_used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_pct=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')

# Build an N-char progress bar for a given percentage
make_bar() {
  pct="$1"; width="$2"
  filled=$(echo "$pct $width" | awk '{f=int($1*$2/100+0.5); if(f>$2) f=$2; print f}')
  bar=""; i=0
  while [ "$i" -lt "$width" ]; do
    if [ "$i" -lt "$filled" ]; then
      bar="${bar}█"
    else
      bar="${bar}░"
    fi
    i=$((i + 1))
  done
  printf "%s" "$bar"
}

out="${model}"

# Session token count
if [ "$has_msgs" = "yes" ]; then
  tok_k=$(echo "$total_in $total_out" | awk '{t=$1+$2; if(t>=1000) printf "%.1fk", t/1000; else printf "%d", t}')
  out="${out}  ${tok_k}tok"
fi

# Context window bar
if [ -n "$ctx_used" ]; then
  ctx_int=$(echo "$ctx_used" | awk '{printf "%d", $1 + 0.5}')
  ctx_bar=$(make_bar "$ctx_used" 10)
  out="${out}  ctx[${ctx_bar}]${ctx_int}%"
else
  out="${out}  ctx[░░░░░░░░░░]"
fi

# 5-hour rate limit bar (only shown when data is available)
if [ -n "$five_pct" ]; then
  five_int=$(echo "$five_pct" | awk '{printf "%d", $1 + 0.5}')
  five_bar=$(make_bar "$five_pct" 10)
  out="${out}  5h[${five_bar}]${five_int}%"
fi

printf "%s" "$out"
