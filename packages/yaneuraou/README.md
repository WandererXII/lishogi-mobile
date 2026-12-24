# YaneuraOu for Android

`src/` comes unmodified from the `source/` directory of
<https://github.com/NanasakiMikan/YaneuraOu/tree/6dcb5edc84e5eac7e16643a0092bd5ba151dd4bd>, the commit
lishogi builds its analysis engine from (`doc/client-engines.md` in lishogi). It is under the GPLv3, see
`LICENSE`.

Only the sources that the Makefile compiles for the edition
`YANEURAOU_ENGINE_SFNN_ka2_4096_8_64_progress8` and the headers they include, on both ABIs, are here. One header is generated:

```sh
python3 tools/build/nnue_arch_gen.py SFNN_ka2_4096_8_64_progress8
```

The engine is built as a program, `libyaneuraou.so`, for arm64 and x86_64. The app runs it as a process of
its own (`lib/src/model/engine/yaneuraou_transport.dart`): it calls `exit()` on errors, and quits when its
input is closed. Android has to extract it from the APK, hence `useLegacyPackaging` in the app's
`build.gradle.kts`.

`assets/eval/` is the network TsuyouraOu 11 mini, by the YaneuraOu project, under the MIT license
(<https://yaneuraou.yaneu.com/2026/10/14/tsuyou-11-mini-micro-released-under-mit-license/>). To replace it, also
change the name of its directory in `lib/yaneuraou.dart`, and the architecture in `android/CMakeLists.txt`.
