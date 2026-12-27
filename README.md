# M3Components

M3Components is a library of reusable Qt Quick controls inspired by Material 3 Expressive. The demo shows buttons, switches, sliders, and progress indicators alongside shared color, typography, and motion tokens.

**Work in progress.** The library is under active development and its APIs may change.

## Build the demo

You will need Qt 6.10 or later with Qt Quick and Qt Shader Tools, CMake 3.22 or later, a Qt-compatible C++ compiler, and Python 3.11 or later with FontTools. On Windows, use a developer shell that matches your Qt kit. The first CMake configure downloads Abseil and Material Color Utilities.

```sh
python -m pip install fonttools
cmake -S . -B build/cmake -DCMAKE_PREFIX_PATH="/path/to/qt-kit"
cmake --build build/cmake --target apptest_button
```

CMake generates a Material Symbols font subset from the QML sources and updates it when they change. 

Set `-DM3_USE_SYMBOLS_SUBSET=OFF` at configure time to use the full font and skip the Python step.

## License

The original M3Components source code is licensed under the [MIT License](LICENSE).

Third-party assets and dependencies retain their respective licenses. See [Third-party notices](THIRD_PARTY_NOTICES.md) for details.
