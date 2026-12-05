#!/bin/sh
# Push the current branch to the build repository mefistofelix/RetroFire (git remote "build"),
# whose Actions build and release the APK. The local clone is shallow (it starts at the
# RetroArch release) and the full RetroArch history is ~800 MB, so the build repository gets
# a compact history: one commit per push, with the tree of HEAD and the subject of HEAD.
# Usage (Git Bash, from the RetroArch checkout): sh pkg/android/retrofire/push-build.sh
set -e
remote=${1:-build}
branch=$(git rev-parse --abbrev-ref HEAD)
git fetch -q "$remote" "$branch" 2>/dev/null && parent="-p FETCH_HEAD" || parent=""
if [ -n "$parent" ] && [ "$(git rev-parse 'FETCH_HEAD^{tree}')" = "$(git rev-parse 'HEAD^{tree}')" ]; then
  echo "$remote/$branch already has this tree"; exit 0
fi
msg="$(git log -1 --format=%s HEAD)

Snapshot of $branch at $(git rev-parse HEAD) (github.com/mefistofelix/RetroArch)."
commit=$(printf '%s\n' "$msg" | git commit-tree 'HEAD^{tree}' $parent)
git push "$remote" "$commit:refs/heads/$branch"
