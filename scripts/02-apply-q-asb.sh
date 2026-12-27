#!/usr/bin/env bash
# Apply LineageOS Q_asb security backport topics to lineage-17.1.
# Google ended Android 10 ASB at 2023-03-05; volunteers backport
# newer fixes as Gerrit topics Q_asb_YYYY-MM (not merged to branch).
# Run from source root after: . build/envsetup.sh
#
# Non-interactive by design (safe on Crave/cloud): never prompts.
# - END defaults to the current month, so 2026+ topics are not missed.
# - Completed topics are recorded in .q_asb_applied.txt; re-runs skip them.
# - On failure the script STOPS (a conflict must not cascade) and exits 1.
#   Check https://review.lineageos.org/q/topic:Q_asb_YYYY-MM :
#   if the topic does not exist, re-run with Q_ASB_SKIP="YYYY-MM,..."
#   if it exists, resolve the conflict, then re-run.
set -uo pipefail

cd "${SRC_DIR:-$HOME/android/lineage-17.1}" || exit 1
# shellcheck disable=SC1091
. build/envsetup.sh

START="${Q_ASB_START:-2023-03}"
END="${Q_ASB_END:-$(date +%Y-%m)}"
SKIP=",${Q_ASB_SKIP:-},"
PROGRESS=".q_asb_applied.txt"
touch "$PROGRESS"

y=${START%-*}; m=${START#*-}; m=$((10#$m))
ey=${END%-*}; em=${END#*-}; em=$((10#$em))

while [ "$y" -lt "$ey" ] || { [ "$y" -eq "$ey" ] && [ "$m" -le "$em" ]; }; do
  ym=$(printf "%04d-%02d" "$y" "$m")
  topic="Q_asb_$ym"
  if grep -qx "$topic" "$PROGRESS"; then
    echo "=== $topic already applied, skipping ==="
  elif [ "${SKIP#*,$ym,}" != "$SKIP" ]; then
    echo "=== $topic in Q_ASB_SKIP, skipping ==="
    echo "$topic" >> "$PROGRESS"
  else
    echo "=== repopick -t $topic ==="
    if repopick -t "$topic"; then
      echo "$topic" >> "$PROGRESS"
    else
      echo "!! $topic failed. Stopping (no prompt, no cascade)." >&2
      echo "   Check https://review.lineageos.org/q/topic:$topic" >&2
      echo "   Topic missing?  Q_ASB_SKIP=\"$ym\" $0" >&2
      echo "   Conflict? Resolve it, then re-run; applied topics are skipped." >&2
      exit 1
    fi
  fi
  m=$((m + 1))
  if [ "$m" -gt 12 ]; then m=1; y=$((y + 1)); fi
done

echo "Q_asb topics applied up to $END (see $PROGRESS)."
echo "Note: SPL string stays at Q-era date; patches are in tree."
echo "Record applied topics in your release notes - do not fake SPL."
