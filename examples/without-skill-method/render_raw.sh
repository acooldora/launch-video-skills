#!/bin/bash
# Render one isolated answer exactly as the model wrote it.
# usage: render_raw.sh <name>
set -e
K=$1; A=${2:-answers}; D=/tmp/raw-films/render${3:-}/$K
rm -rf $D; mkdir -p $D/src $D/out
python3 - "$K" "$D" "$A" <<'EOF'
import re, sys
k, d, a = sys.argv[1], sys.argv[2], sys.argv[3]
a = open(f'/tmp/raw-films/{a}/{k}.md', encoding='utf-8').read()
blocks = re.findall(r"```(?:tsx|typescript|ts|jsx)?\n(.*?)```", a, re.S)
code = max(blocks, key=len) if blocks else a
open(f'{d}/src/Film.tsx', 'w', encoding='utf-8').write(code)
open(f'{d}/src/index.ts', 'w').write("import {registerRoot} from 'remotion';\nimport {Root} from './Root';\nregisterRoot(Root);\n")
open(f'{d}/src/Root.tsx', 'w').write(
    "import React from 'react';\nimport {Composition} from 'remotion';\nimport {Film, DURATION_IN_FRAMES} from './Film';\n"
    "export const Root: React.FC = () => <Composition id=\"Film\" component={Film} durationInFrames={DURATION_IN_FRAMES} fps={30} width={1920} height={1080} />;\n")
EOF
cd $D && ln -sfn /tmp/repo-nm/node_modules node_modules
npx remotion render src/index.ts Film out/$K.mp4 --codec h264 --crf 12 --pixel-format yuv420p --concurrency 2 \
  --browser-executable "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" > out/render.log 2>&1 \
  && echo "$K rendered" || { echo "$K FAILED"; grep -v '^\s*at ' out/render.log | grep -i -m3 'error'; }
