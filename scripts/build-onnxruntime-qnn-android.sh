#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 /path/to/onnxruntime/source" >&2
  exit 2
fi

ORT_SOURCE="$1"
ANDROID_SDK_PATH="${ANDROID_SDK_PATH:-${ANDROID_HOME:-}}"
ANDROID_NDK_PATH="${ANDROID_NDK_PATH:-}"
QNN_HOME="${QNN_HOME:-${QNN_SDK_ROOT:-}}"
ANDROID_ABI="${ANDROID_ABI:-arm64-v8a}"
ANDROID_API="${ANDROID_API:-27}"

if [[ -z "$ANDROID_SDK_PATH" ]]; then
  echo "Set ANDROID_HOME or ANDROID_SDK_PATH" >&2
  exit 2
fi

if [[ -z "$ANDROID_NDK_PATH" ]]; then
  latest_ndk="$(find "$ANDROID_SDK_PATH/ndk" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -V | tail -1 || true)"
  if [[ -z "$latest_ndk" ]]; then
    echo "Set ANDROID_NDK_PATH or install an Android NDK under $ANDROID_SDK_PATH/ndk" >&2
    exit 2
  fi
  ANDROID_NDK_PATH="$latest_ndk"
fi

if [[ -z "$QNN_HOME" ]]; then
  echo "Set QNN_HOME or QNN_SDK_ROOT to the Qualcomm AI Runtime SDK path" >&2
  exit 2
fi

cd "$ORT_SOURCE"

./build.sh \
  --android \
  --android_sdk_path "$ANDROID_SDK_PATH" \
  --android_ndk_path "$ANDROID_NDK_PATH" \
  --android_abi "$ANDROID_ABI" \
  --android_api "$ANDROID_API" \
  --build_shared_lib \
  --build_java \
  --use_qnn static_lib \
  --qnn_home "$QNN_HOME"

