# Qualcomm QNN on Android

This fork selects Qualcomm QNN HTP acceleration at runtime when the APK is built with the QNN-enabled Android ONNX Runtime package.

## Runtime behavior

The native TTS engine initializes with `accelerator = "auto"` by default.

Startup order:

1. If `libQnnHtp.so` exists in the app native library directory, try ONNX Runtime's `QNNExecutionProvider` with the HTP backend.
2. If QNN initialization fails for a model, log the failure and fall back to XNNPACK.
3. If XNNPACK initialization fails, fall back to plain CPU.

This keeps non-Qualcomm devices usable while allowing Snapdragon devices to use the HTP/NPU path when the model is accepted by QNN.

## Maven QNN build

The app depends on:

```gradle
implementation 'com.microsoft.onnxruntime:onnxruntime-android-qnn:1.26.0'
```

That package includes the Android ONNX Runtime build with QNN Execution Provider support and depends on Qualcomm's QNN runtime package:

```text
com.qualcomm.qti:qnn-runtime:2.42.0
```

Gradle packages the native QNN runtime libraries from those AARs into the APK.

## Source build fallback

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

## Optional local backend libraries

If testing a different QAIRT version outside Maven Central, place Qualcomm backend libraries under:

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

Do not commit Qualcomm SDK binaries unless their license explicitly allows redistribution. Prefer the Maven package for repeatable app builds.

## Model caveats

QNN HTP support is not automatic for every ONNX graph. The provider may reject models with unsupported operators, dynamic shapes, or unsupported data types. For best NPU performance, expect a second phase:

1. Fix dynamic shapes where possible.
2. Quantize or convert models into a QNN-friendly format.
3. Enable QNN context caching after the graph successfully compiles on device.
