#!/usr/bin/env bash
# Instala las herramientas de edición de video: FFmpeg, yt-dlp, whisper.cpp
# (+ modelo multilingüe para español), Remotion y HyperFrames.
# Idempotente: si algo ya está instalado, lo salta.
#
# Uso:   bash setup.sh            (modelo por defecto: small)
#        WHISPER_MODEL=medium bash setup.sh
#
# Todo queda en $TOOLS_DIR (por defecto ~/video-tools).
set -euo pipefail

TOOLS_DIR="${TOOLS_DIR:-$HOME/video-tools}"
WHISPER_MODEL="${WHISPER_MODEL:-small}"   # multilingüe; tiny/base/small/medium/large-v3-turbo
REMOTION_VERSION="${REMOTION_VERSION:-4.0.547}"
mkdir -p "$TOOLS_DIR"

log() { printf '\n\033[1;36m==> %s\033[0m\n' "$*"; }

apt_install() {
  local missing=()
  for p in "$@"; do dpkg -s "$p" >/dev/null 2>&1 || missing+=("$p"); done
  [ ${#missing[@]} -eq 0 ] && return 0
  local SUDO=""; [ "$(id -u)" -ne 0 ] && SUDO="sudo"
  $SUDO apt-get install -y -qq "${missing[@]}" || { $SUDO apt-get update -qq && $SUDO apt-get install -y -qq "${missing[@]}"; }
}

# ---------- 1. FFmpeg (+ build tools, espeak-ng para generar audios de prueba) ----------
log "FFmpeg"
command -v ffmpeg >/dev/null || apt_install ffmpeg
command -v cmake >/dev/null && command -v g++ >/dev/null || apt_install cmake g++ make
command -v espeak-ng >/dev/null || apt_install espeak-ng || true
ffmpeg -version | head -1

# ---------- 2. yt-dlp ----------
log "yt-dlp"
pip install -q -U yt-dlp 2>/dev/null || pip install -q -U --break-system-packages yt-dlp
yt-dlp --version

# ---------- 3. whisper.cpp + modelo ----------
log "whisper.cpp"
WDIR="$TOOLS_DIR/whisper.cpp"
[ -d "$WDIR" ] || git clone --depth 1 https://github.com/ggml-org/whisper.cpp.git "$WDIR"
if [ ! -x "$WDIR/build/bin/whisper-cli" ]; then
  cmake -S "$WDIR" -B "$WDIR/build" -DCMAKE_BUILD_TYPE=Release -DWHISPER_BUILD_TESTS=OFF >/dev/null
  cmake --build "$WDIR/build" -j"$(nproc)" --config Release --target whisper-cli >/dev/null
fi
[ -f "$WDIR/models/ggml-$WHISPER_MODEL.bin" ] || sh "$WDIR/models/download-ggml-model.sh" "$WHISPER_MODEL"
ln -sf "$WDIR/build/bin/whisper-cli" /usr/local/bin/whisper-cli 2>/dev/null || true
echo "whisper-cli + models/ggml-$WHISPER_MODEL.bin OK"

# ---------- 4. HyperFrames ----------
log "HyperFrames"
command -v hyperframes >/dev/null || npm install -g --no-audit --no-fund hyperframes
hyperframes --version

# ---------- 5. Remotion (proyecto plantilla) ----------
log "Remotion"
RDIR="$TOOLS_DIR/remotion-test"
mkdir -p "$RDIR/src"
if [ ! -f "$RDIR/package.json" ]; then
  cat > "$RDIR/package.json" <<EOF
{ "name": "remotion-test", "private": true, "type": "module",
  "dependencies": { "remotion": "$REMOTION_VERSION", "@remotion/cli": "$REMOTION_VERSION",
                    "react": "19.1.0", "react-dom": "19.1.0" } }
EOF
  cat > "$RDIR/src/index.ts" <<'EOF'
import {registerRoot} from 'remotion';
import {Root} from './Root';
registerRoot(Root);
EOF
  cat > "$RDIR/src/Root.tsx" <<'EOF'
import {Composition, AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig} from 'remotion';
const Hola: React.FC = () => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();
  const s = spring({frame, fps});
  const opacity = interpolate(frame, [120, 150], [1, 0], {extrapolateLeft: 'clamp', extrapolateRight: 'clamp'});
  return (
    <AbsoluteFill style={{background: 'linear-gradient(135deg,#1e1b4b,#7c3aed)', justifyContent: 'center', alignItems: 'center'}}>
      <h1 style={{color: 'white', fontSize: 110, fontFamily: 'sans-serif', transform: `scale(${s})`, opacity}}>¡Hola desde Remotion!</h1>
    </AbsoluteFill>
  );
};
export const Root: React.FC = () => (
  <Composition id="Hola" component={Hola} durationInFrames={150} fps={30} width={1920} height={1080} />
);
EOF
fi
[ -d "$RDIR/node_modules/remotion" ] || (cd "$RDIR" && npm install --no-audit --no-fund >/dev/null)
echo "Proyecto Remotion en $RDIR"

# ---------- Chromium headless ----------
# Remotion e HyperFrames intentan descargar su propio Chrome (remotion.media,
# etc.), que puede estar bloqueado. Si hay un Chromium preinstalado, se usa ese.
CHROME=""
for c in /opt/pw-browsers/chromium_headless_shell-*/chrome-headless-shell-linux64/chrome-headless-shell; do
  [ -x "$c" ] && CHROME="$c"
done
ENV_FILE="$TOOLS_DIR/env.sh"
{
  echo "export TOOLS_DIR=\"$TOOLS_DIR\""
  echo "export WHISPER_MODEL_PATH=\"$WDIR/models/ggml-$WHISPER_MODEL.bin\""
  if [ -n "$CHROME" ]; then
    echo "export PRODUCER_HEADLESS_SHELL_PATH=\"$CHROME\"   # HyperFrames"
    echo "export REMOTION_CHROME=\"$CHROME\"   # usar: npx remotion render ... --browser-executable=\$REMOTION_CHROME"
  fi
} > "$ENV_FILE"

log "Listo. Ejecuta: source $ENV_FILE"
cat <<EOF
Ejemplos:
  cd $RDIR && npx remotion render src/index.ts Hola out/hola.mp4 \${REMOTION_CHROME:+--browser-executable=\$REMOTION_CHROME}
  whisper-cli -m \$WHISPER_MODEL_PATH -l es -f audio16k.wav -osrt
  yt-dlp -o '%(title)s.%(ext)s' <URL>
  hyperframes init mi-video --example blank --non-interactive && cd mi-video && hyperframes render
EOF
