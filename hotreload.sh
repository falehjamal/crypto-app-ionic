#!/bin/bash

set -euo pipefail

BUILD_PID=""
VITE_PID=""

cleanup() {
  if [ -n "$BUILD_PID" ]; then
    kill "$BUILD_PID" 2>/dev/null || true
  fi
  if [ -n "$VITE_PID" ]; then
    kill "$VITE_PID" 2>/dev/null || true
  fi
}

trap cleanup EXIT

ANDROID_SDK_HOME="${ANDROID_HOME:-}"
if [ -z "$ANDROID_SDK_HOME" ] && [ -n "${LOCALAPPDATA:-}" ]; then
  CANDIDATE="$LOCALAPPDATA/Android/Sdk"
  if [ -d "$CANDIDATE" ]; then
    ANDROID_SDK_HOME="$CANDIDATE"
  fi
fi

if [ -n "$ANDROID_SDK_HOME" ] && [ -d "$ANDROID_SDK_HOME/platform-tools" ]; then
  export PATH="$ANDROID_SDK_HOME/platform-tools:$PATH"
fi

export VITE_ENABLE_LEGACY=false
export VITE_EMPTY_OUT_DIR=false

echo "Menyalakan build watcher..."
npm run build -- --watch &
BUILD_PID=$!

echo "Menyalakan Vite dev server..."
npx vite --host=0.0.0.0 --port=8100 &
VITE_PID=$!

echo "Menunggu dist/index.html pertama kali dihasilkan..."
until [ -f "dist/index.html" ]; do
  sleep 1
done

DEVICE=$(adb devices | sed -n '2p' | cut -f1)

if [ -z "$DEVICE" ]; then
  echo "Tidak ada device yang terdeteksi via adb."
  exit 1
fi

if [ -z "${LIVERELOAD_URL:-}" ]; then
  echo "Mendaftarkan adb reverse untuk port 8100..."
  if adb reverse tcp:8100 tcp:8100; then
    LIVERELOAD_URL="http://localhost:8100"
  else
    echo "Gagal menjalankan adb reverse. Atur variabel LIVERELOAD_URL secara manual."
    exit 1
  fi
fi

echo "Menjalankan ke device: $DEVICE"
npx ionic cap run android -l --external --livereload-url "$LIVERELOAD_URL" --target "$DEVICE"
