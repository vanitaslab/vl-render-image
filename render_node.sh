#!/bin/bash
# usage: render_node <job.json> [chunk i/n]   Renders one shot (or one chunk of it) with build_shot.py, logs per-frame time.
set -e
JOB=$1; CHUNK=$2
OUT=$(python3 -c "import json,sys;print(json.load(open(sys.argv[1]))['out'])" "$JOB" 2>/dev/null || /opt/blender/5.*/python/bin/python3.* -c "import json,sys;print(json.load(open(sys.argv[1]))['out'])" "$JOB")
mkdir -p "$OUT"
EXTRA=(); [ -n "$CHUNK" ] && EXTRA=(--chunk "$CHUNK")
blender -b --factory-startup -P /workspace/vanitas_lab/pipeline/blender/build_shot.py -- --job "$JOB" "${EXTRA[@]}" 2>&1 | tee -a "$OUT/blender_${CHUNK//\//of}.log"
