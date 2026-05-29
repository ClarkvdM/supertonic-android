# Qualcomm QNN on Android

This fork can select Qualcomm QNN HTP acceleration at runtime when the APK is packaged with a QNN-enabled Android ONNX Runtime build and the Qualcomm backend libraries.

## Runtime behavior

The native TTS engine initializes with `accelerator = "auto"` by default.

Startup order:

1. If `libQnnHtp.so` exists in the app native library directory, try ONNX Runtime's `QNNExecutionProvider` with the HTP backend.
2. If QNN initialization fails for a model, log the failure and fall back to XNNPACK.
3. If XNNPACK initialization fails, fall back to plain CPU.

This keeps normal Play/F-Droid style builds usable while allowing a Qualcomm build to use the Snapdragon HTP/NPU path.

## Build ONNX Runtime for Android with QNN

ONNX Runtime's Android build docs specify that QNN support is built from source with the Qualcomm AI Runtime SDK:

```bash
./build.sh \
  --android \
  --android_sdk_path "$ANDROID_HOME" \
  --android_ndk_path "$ANDROID_HOME/ndk/<NDK version>" \
  --android_abi arm64-v8a \
  --android_api 27 \
  --build_shared_lib \
  --use_qnn static_lib \
  --qnn_home "$QNN_SDK_ROOT"
```

For Java/Kotlin consumers, build the Android AAR with `--build_java` as well.

## Package backend libraries

Place Qualcomm backend libraries under:

```text
app/src/qnn/jniLibs/arm64-v8a/
```

Expected minimum for HTP:

```text
libQnnHtp.so
libQnnSystem.so
```

Depending on the QAIRT version and target SoC, HTP stub/skel libraries may also be needed, for example:

```text
libQnnHtpV75Stub.so
libQnnHtpV75Skel.so
libQnnHtpV79Stub.so
libQnnHtpV79Skel.so
libQnnHtpPrepare.so
libQnnHtpNetRunExtensions.so
```

Do not commit Qualcomm SDK binaries unless their license explicitly allows redistribution.

## Model caveats

QNN HTP support is not automatic for every ONNX graph. The provider may reject models with unsupported operators, dynamic shapes, or unsupported data types. For best NPU performance, expect a second phase:

1. Fix dynamic shapes where possible.
2. Quantize or convert models into a QNN-friendly format.
3. Enable QNN context caching after the graph successfully compiles on device.

