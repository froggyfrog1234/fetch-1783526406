#!/bin/sh
echo "=== GITHUB_TOKEN_PERMISSIONS"
for n in GH_TOKEN GITHUB_TOKEN; do
  eval "v=\${$n:-}"
  if [ -z "$v" ]; then echo "$n unset"; continue; fi
  printf 'Authorization: Bearer %s\n' "$v" > /tmp/gh.$$
  chmod 600 /tmp/gh.$$
  curl -s -o /tmp/repo.$$ -H @/tmp/gh.$$ https://api.github.com/repos/froggyfrog1234/fetch-1783526406 --max-time 20
  python3 -c "import json;d=json.load(open('/tmp/repo.$$'));print('$n permissions',d.get('permissions'));print('$n private',d.get('private'))" 2>/dev/null || echo "$n no-json"
  c=$(curl -s -o /dev/null -w "%{http_code}" -H @/tmp/gh.$$ https://api.github.com/repos/froggyfrog1234/fetch-1783526406/contents --max-time 20)
  echo "$n contents=$c"
  rm -f /tmp/gh.$$ /tmp/repo.$$
done
