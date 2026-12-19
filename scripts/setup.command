#!/usr/bin/env bash
# One time setup: link this folder to github.com/jersme/Claude-skills-collection using the jersme SSH key.
cd "$(dirname "$0")/.." || exit 1
ROOT="$(pwd)"
LOG="$ROOT/scripts/setup.log"
exec > >(tee "$LOG") 2>&1
REPO="jersme/Claude-skills-collection.git"
echo "Setup started $(date)"

greets_jersme() { grep -q "Hi jersme!" <<<"$1"; }

HOST=""; KEY=""
# 1. Try GitHub host aliases from ~/.ssh/config, plus github.com itself
hosts=$(awk 'tolower($1)=="host"{for(i=2;i<=NF;i++) print $i}' ~/.ssh/config 2>/dev/null | grep -i github | grep -v '[*?]')
for h in $hosts github.com; do
  out=$(ssh -T -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new "git@$h" 2>&1)
  echo "host $h -> $(head -1 <<<"$out")"
  if greets_jersme "$out"; then HOST="$h"; break; fi
done
# 2. Otherwise try each private key directly against github.com
if [ -z "$HOST" ]; then
  for k in ~/.ssh/*; do
    [ -f "$k" ] && [ -f "$k.pub" ] || continue
    out=$(ssh -T -i "$k" -o IdentitiesOnly=yes -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new git@github.com 2>&1)
    echo "key $(basename "$k") -> $(head -1 <<<"$out")"
    if greets_jersme "$out"; then HOST="github.com"; KEY="$k"; break; fi
  done
fi
if [ -z "$HOST" ]; then echo "RESULT: FAIL no SSH key authenticates as jersme"; exit 1; fi
echo "Using host=$HOST key=${KEY:-from ssh config}"

[ -d .git ] || git init -q -b main
git remote remove origin 2>/dev/null
git remote add origin "git@$HOST:$REPO"
if [ -n "$KEY" ]; then git config core.sshCommand "ssh -i \"$KEY\" -o IdentitiesOnly=yes"; fi

# Commit as jersme (GitHub noreply address), never the Deloitte identity
ID=$(curl -s https://api.github.com/users/jersme | awk -F': ' '/"id":/{gsub(/,/,"",$2);print $2;exit}')
git config user.name "jersme"
git config user.email "${ID:+$ID+}jersme@users.noreply.github.com"
echo "Commit identity: $(git config user.name) <$(git config user.email)>"

bash scripts/sync.sh "Initial commit: skills collection framework" && echo "RESULT: OK" || echo "RESULT: FAIL sync"
echo "You can close this window."
