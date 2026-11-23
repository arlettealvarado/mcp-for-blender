#!/usr/bin/env bash
# Instala el kit de edición de video: FFmpeg, yt-dlp, HyperFrames, Remotion y whisper.cpp.
# Idempotente: si algo ya está instalado, lo salta. Uso:
#   bash setup.sh                     # instala todo en ~/video-tools
#   WHISPER_MODEL=medium bash setup.sh   # otro modelo (tiny, base, small, medium, large-v3-turbo...)
#   VIDEO_TOOLS_DIR=/ruta bash setup.sh
set -uo pipefail

TOOLS="${VIDEO_TOOLS_DIR:-$HOME/video-tools}"
# "small" multilingüe: buen equilibrio calidad/velocidad en español en CPU.
# Para mejor calidad en español: large-v3-turbo (1.6 GB, más lento).
WHISPER_MODEL="${WHISPER_MODEL:-small}"
mkdir -p "$TOOLS"
SUDO=""; [ "$(id -u)" -ne 0 ] && command -v sudo >/dev/null && SUDO="sudo"

ok()   { echo -e "\033[32m[OK]\033[0m $*"; }
warn() { echo -e "\033[33m[!!]\033[0m $*"; }
step() { echo -e "\n\033[36m==> $*\033[0m"; }

# 1. FFmpeg ---------------------------------------------------------------
step "FFmpeg"
if ! command -v ffmpeg >/dev/null; then
  $SUDO apt-get update -qq && $SUDO apt-get install -y -qq ffmpeg
fi
command -v ffmpeg >/dev/null && ok "$(ffmpeg -version | head -1)" || warn "FFmpeg no se pudo instalar"

# 2. yt-dlp ---------------------------------------------------------------
step "yt-dlp"
pip install -q -U yt-dlp 2>/dev/null || pip install -q -U --break-system-packages yt-dlp
command -v yt-dlp >/dev/null && ok "yt-dlp $(yt-dlp --version)" || warn "yt-dlp falló"

# 3. HyperFrames (CLI global, requiere Node 22+) ---------------------------
step "HyperFrames"
command -v hyperframes >/dev/null || npm i -g hyperframes >/dev/null 2>&1
command -v hyperframes >/dev/null && ok "hyperframes $(hyperframes --version)" || warn "HyperFrames falló"

# Chromium local (evita que Remotion/HyperFrames descarguen uno propio)
CHROME=""
for c in /opt/pw-browsers/chromium_headless_shell-*/chrome-headless-shell-linux64/chrome-headless-shell \
         /opt/pw-browsers/chromium-*/chrome-linux64/chrome "$(command -v chromium 2>/dev/null)"; do
  [ -x "$c" ] && { CHROME="$c"; break; }
done
[ -n "$CHROME" ] && ok "Chromium: $CHROME" || warn "Sin Chromium local; Remotion intentará descargar uno"

# 4. Remotion (proyecto base en $TOOLS/remotion) ---------------------------
step "Remotion"
R="$TOOLS/remotion"
mkdir -p "$R/src"
if [ ! -d "$R/node_modules/@remotion/cli" ]; then
  (cd "$R" && [ -f package.json ] || npm init -y >/dev/null)
  (cd "$R" && npm i remotion @remotion/cli react react-dom >/dev/null 2>&1)
fi
[ -f "$R/src/index.ts" ] || cat > "$R/src/index.ts" <<'EOF'
import {registerRoot} from 'remotion';
import {RemotionRoot} from './Root';
registerRoot(RemotionRoot);
EOF
[ -f "$R/src/Root.tsx" ] || cat > "$R/src/Root.tsx" <<'EOF'
import React from 'react';
import {Composition, AbsoluteFill, useCurrentFrame, interpolate, spring, useVideoConfig} from 'remotion';
const Hola: React.FC = () => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const scale = spring({frame, fps});
  const opacity = interpolate(frame, [120, 150], [1, 0], {extrapolateLeft: 'clamp'});
  return (
    <AbsoluteFill style={{background: 'linear-gradient(135deg,#1e3a8a,#9333ea)', justifyContent: 'center', alignItems: 'center'}}>
      <h1 style={{color: 'white', fontSize: 120, fontFamily: 'sans-serif', transform: `scale(${scale})`, opacity}}>¡Hola, Remotion!</h1>
    </AbsoluteFill>
  );
};
export const RemotionRoot: React.FC = () => (
  <Composition id="Hola" component={Hola} durationInFrames={150} fps={30} width={1280} height={720} />
);
EOF
[ -f "$R/tsconfig.json" ] || cat > "$R/tsconfig.json" <<'EOF'
{
  "compilerOptions": {
    "target": "ES2018", "module": "commonjs", "jsx": "react-jsx", "strict": true,
    "noEmit": true, "lib": ["es2015", "DOM"], "esModuleInterop": true, "skipLibCheck": true
  },
  "exclude": ["remotion.config.ts"]
}
EOF
if [ -n "$CHROME" ]; then
  cat > "$R/remotion.config.ts" <<EOF
import {Config} from '@remotion/cli/config';
Config.setBrowserExecutable('$CHROME');
EOF
fi
[ -d "$R/node_modules/remotion" ] && ok "Remotion $(node -p "require('$R/node_modules/remotion/package.json').version") en $R" || warn "Remotion falló"
echo "    Render de prueba: cd $R && npx remotion render src/index.ts Hola out/hola.mp4"

# 5. whisper.cpp + modelo ---------------------------------------------------
step "whisper.cpp"
W="$TOOLS/whisper.cpp"
[ -d "$W/.git" ] || git clone --depth 1 https://github.com/ggml-org/whisper.cpp "$W"
if [ ! -x "$W/build/bin/whisper-cli" ]; then
  cmake -S "$W" -B "$W/build" -DCMAKE_BUILD_TYPE=Release -DWHISPER_BUILD_TESTS=OFF >/dev/null
  cmake --build "$W/build" -j"$(nproc)" --config Release >/dev/null
fi
if [ -x "$W/build/bin/whisper-cli" ]; then
  $SUDO ln -sf "$W/build/bin/whisper-cli" /usr/local/bin/whisper-cli
  ok "whisper-cli compilado y enlazado en /usr/local/bin"
else
  warn "whisper.cpp no compiló"
fi
MODEL_FILE="$W/models/ggml-$WHISPER_MODEL.bin"
if [ ! -s "$MODEL_FILE" ]; then
  bash "$W/models/download-ggml-model.sh" "$WHISPER_MODEL" >/dev/null 2>&1
fi
if [ -s "$MODEL_FILE" ] && [ "$(stat -c%s "$MODEL_FILE")" -gt 10000000 ]; then
  ok "Modelo: $MODEL_FILE"
  echo "    Transcribir en español: whisper-cli -m $MODEL_FILE -l es -f audio.wav -osrt"
else
  rm -f "$MODEL_FILE"
  warn "No se pudo descargar el modelo '$WHISPER_MODEL' (¿huggingface.co bloqueado por la red?)"
fi

step "Listo. Herramientas en $TOOLS"
