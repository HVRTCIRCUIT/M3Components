include(FetchContent)

if(POLICY CMP0135)
    cmake_policy(SET CMP0135 NEW)
endif()

if(NOT CMAKE_CXX_STANDARD OR CMAKE_CXX_STANDARD LESS 17)
    set(CMAKE_CXX_STANDARD 17)
endif()

if(NOT TARGET absl::strings)
    FetchContent_Declare(abseil
        URL https://codeload.github.com/abseil/abseil-cpp/tar.gz/refs/tags/20250127.1
        DOWNLOAD_NAME abseil-cpp.tar.gz
        URL_HASH SHA256=b396401fd29e2e679cace77867481d388c807671dc2acc602a0259eeb79b7811
    )
    FetchContent_MakeAvailable(abseil)
endif()

FetchContent_Declare(material_color_utilities
    URL https://codeload.github.com/material-foundation/material-color-utilities/tar.gz/e7dd2e6b54aa20d9a820aa11598a020e04ff9aa1
    DOWNLOAD_NAME material-color-utilities.tar.gz
    URL_HASH SHA256=2767f54df10daf3fe684e806eecfdf1ccbfb950e1ee800d7b21e1b42fd56a1dc
)
FetchContent_MakeAvailable(material_color_utilities)

set(m3_mcu_cpp "${material_color_utilities_SOURCE_DIR}/cpp")
set(m3_hct_solver "${m3_mcu_cpp}/cam/hct_solver.cc")
set(m3_color_utils "${m3_mcu_cpp}/utils/utils.cc")
if(MSVC)
    # Translate upstream C-style compound literals to standard C++ aggregates.
    # Patch copies in the build tree so a supplied checkout stays pristine.
    set(m3_msvc_source "${CMAKE_CURRENT_BINARY_DIR}/mcu-msvc")
    foreach(file IN ITEMS cpp/cam/viewing_conditions.h cpp/cam/hct_solver.cc cpp/utils/utils.cc)
        file(READ "${material_color_utilities_SOURCE_DIR}/${file}" source)
        string(REPLACE "(ViewingConditions){" "ViewingConditions{" source "${source}")
        string(REPLACE "(Vec3){" "Vec3{" source "${source}")
        file(GENERATE OUTPUT "${m3_msvc_source}/${file}" CONTENT "${source}")
    endforeach()
    set(m3_hct_solver "${m3_msvc_source}/cpp/cam/hct_solver.cc")
    set(m3_color_utils "${m3_msvc_source}/cpp/utils/utils.cc")
    set_source_files_properties("${m3_hct_solver}" "${m3_color_utils}" PROPERTIES GENERATED TRUE)
endif()

add_library(m3_material_colors STATIC
    "${m3_mcu_cpp}/cam/cam.cc"
    "${m3_mcu_cpp}/cam/hct.cc"
    "${m3_hct_solver}"
    "${m3_mcu_cpp}/cam/viewing_conditions.cc"
    "${m3_mcu_cpp}/contrast/contrast.cc"
    "${m3_mcu_cpp}/dislike/dislike.cc"
    "${m3_mcu_cpp}/dynamiccolor/dynamic_color.cc"
    "${m3_mcu_cpp}/dynamiccolor/dynamic_scheme.cc"
    "${m3_mcu_cpp}/dynamiccolor/material_dynamic_colors.cc"
    "${m3_mcu_cpp}/palettes/tones.cc"
    "${m3_mcu_cpp}/scheme/scheme_expressive.cc"
    "${m3_mcu_cpp}/scheme/scheme_fruit_salad.cc"
    "${m3_mcu_cpp}/scheme/scheme_monochrome.cc"
    "${m3_mcu_cpp}/scheme/scheme_neutral.cc"
    "${m3_mcu_cpp}/scheme/scheme_rainbow.cc"
    "${m3_mcu_cpp}/scheme/scheme_tonal_spot.cc"
    "${m3_mcu_cpp}/scheme/scheme_vibrant.cc"
    "${m3_color_utils}"
)
set_target_properties(m3_material_colors PROPERTIES POSITION_INDEPENDENT_CODE ON)
target_include_directories(m3_material_colors PUBLIC "${material_color_utilities_SOURCE_DIR}")
target_link_libraries(m3_material_colors PRIVATE absl::strings)
if(MSVC)
    target_include_directories(m3_material_colors BEFORE PRIVATE "${m3_msvc_source}")
    target_compile_definitions(m3_material_colors PRIVATE _USE_MATH_DEFINES)
endif()

set_source_files_properties(components/M3StepperButton.qml
    PROPERTIES QT_RESOURCE_ALIAS "M3StepperButton.qml")
set_source_files_properties(components/M3SplitButton.qml
    PROPERTIES QT_RESOURCE_ALIAS "M3SplitButton.qml")
set_source_files_properties(components/M3SelectButton.qml
    PROPERTIES QT_RESOURCE_ALIAS "M3SelectButton.qml")

set_source_files_properties(components/M3Button.qml
    PROPERTIES QT_RESOURCE_ALIAS "M3Button.qml")
set_source_files_properties(components/M3ButtonGroup.qml
    PROPERTIES QT_RESOURCE_ALIAS "M3ButtonGroup.qml")

set(m3_qml_files
    components/M3StepperButton.qml
    components/M3SplitButton.qml
    components/M3SelectButton.qml
    components/M3Button.qml
    components/M3Symbol.qml
    components/M3PressRipple.qml
    components/M3ButtonGroup.qml
    components/M3LoadingIndicator.qml
    components/M3LinearProgressIndicator.qml
    components/M3Slider.qml
    components/M3Switch.qml
    components/M3Toolbar.qml
    components/M3ToolbarButton.qml
    components/M3PlainTooltip.qml
)

set(m3_symbols_font assets/fonts/MaterialSymbolsRounded-Variable.ttf)
if(M3_USE_SYMBOLS_SUBSET)
    find_package(Python3 3.8 REQUIRED COMPONENTS Interpreter)
    execute_process(
        COMMAND "${Python3_EXECUTABLE}" -c "import fontTools.subset"
        RESULT_VARIABLE m3_fonttools_result
        ERROR_QUIET
    )
    if(NOT m3_fonttools_result EQUAL 0)
        message(FATAL_ERROR
            "Install FontTools with ${Python3_EXECUTABLE} -m pip install fonttools, "
            "or configure with M3_USE_SYMBOLS_SUBSET=OFF to use the full font.")
    endif()

    set(m3_symbols_qml_files ${m3_qml_files})
    list(TRANSFORM m3_symbols_qml_files PREPEND "${CMAKE_CURRENT_SOURCE_DIR}/")
    list(APPEND m3_symbols_qml_files ${M3_SYMBOLS_APP_QML_FILES})
    set(m3_symbols_source "${CMAKE_CURRENT_SOURCE_DIR}/${m3_symbols_font}")
    set(m3_symbols_script "${CMAKE_CURRENT_SOURCE_DIR}/subset_material_symbols.py")
    set(m3_symbols_font "${CMAKE_CURRENT_BINARY_DIR}/MaterialSymbolsRounded-Subset.ttf")
    add_custom_command(
        OUTPUT "${m3_symbols_font}"
        COMMAND "${Python3_EXECUTABLE}" "${m3_symbols_script}"
            --font "${m3_symbols_source}" --output "${m3_symbols_font}"
            ${m3_symbols_qml_files}
        DEPENDS "${m3_symbols_script}" "${m3_symbols_source}" ${m3_symbols_qml_files}
        COMMENT "Subsetting Material Symbols Rounded"
        VERBATIM
    )
    set_source_files_properties("${m3_symbols_font}" PROPERTIES
        QT_RESOURCE_ALIAS "assets/fonts/MaterialSymbolsRounded-Variable.ttf")
endif()

qt_add_qml_module(m3_ui
    STATIC
    URI m3
    PLUGIN_TARGET m3_ui_plugin
    RESOURCE_PREFIX /qt/qml
    QML_FILES
        ${m3_qml_files}
    RESOURCES
        assets/shaders/loading-contours.png
        assets/fonts/RobotoFlex-Variable.ttf
        assets/fonts/GoogleSansFlex-Variable.ttf
        "${m3_symbols_font}"
        assets/fonts/MaterialSymbolsRounded-LICENSE.txt
        assets/fonts/RobotoFlex-OFL.txt
        assets/fonts/GoogleSansFlex-OFL.txt
    SOURCES
        M3Palette.cpp
        M3Palette.h
        M3Typography.h
        M3Tokens.h
        anim/MotionTokens.h
)

find_package(Qt6 REQUIRED COMPONENTS ShaderTools)

target_include_directories(m3_ui PRIVATE ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_CURRENT_SOURCE_DIR}/anim)
target_link_libraries(m3_ui PRIVATE Qt6::Quick m3_material_colors)

qt_add_shaders(m3_ui m3_progress_shaders
    PREFIX "/qt/qml/m3"
    FILES
        assets/shaders/linear-progress-wave.frag
        assets/shaders/press-ripple.frag
        assets/shaders/loading-morph.frag
)
