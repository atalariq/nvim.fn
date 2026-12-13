#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
patterns=(
  '/home/[A-Za-z0-9._-]+' '/Users/[A-Za-z0-9._-]+'
  'sk-[A-Za-z0-9]{20,}' 'xox[baprs]-' 'ghp_[A-Za-z0-9]{20,}' 'BEGIN (OPENSSH|RSA|AGE) PRIVATE KEY'
)
# Host-specific needles come from CI, never from this public file.
if [[ -n ${PRIVATE_NEEDLES:-} ]]; then
  IFS=',' read -ra extra <<<"$PRIVATE_NEEDLES"
  patterns+=("${extra[@]}")
fi
status=0
index=0
for pattern in "${patterns[@]}"; do
  index=$((index + 1))
  rc=0
  matches="$(grep -rlIE --exclude-dir=.git --exclude-dir=.direnv --exclude-dir=result --exclude=check-public.sh -- "$pattern" . 2>/dev/null)" || rc=$?
  if ((rc == 2)); then
    printf 'public check: rule %d could not scan\n' "$index" >&2
    status=1
  elif [[ -n $matches ]]; then
    if [[ -n ${CI:-} ]]; then
      count=$(printf '%s\n' "$matches" | wc -l | tr -d ' ')
      printf 'public check: rule %d matched in %d file(s)\n' "$index" "$count" >&2
    else
      printf 'public check: rule %d matched in:\n%s\n' "$index" "$matches" >&2
    fi
    status=1
  fi
done
if ! command -v gitleaks >/dev/null 2>&1; then
  printf 'public check: gitleaks is required\n' >&2
  status=1
else
  gitleaks dir . --config .gitleaks.toml --redact --no-banner || status=1
  gitleaks git . --config .gitleaks.toml --redact --no-banner || status=1
fi
[ -f LICENSE ] || { printf 'public check: LICENSE is missing\n' >&2; status=1; }
[ "$status" -eq 0 ] && printf 'public check: clean\n'
exit "$status"
