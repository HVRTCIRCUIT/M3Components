cmake_minimum_required(VERSION 3.16)

project(test_button VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.10)

# Content of downloaded design from Figma to Qt or similar
if (EXISTS "${CMAKE_CURRENT_LIST_DIR}/importedcontent/CMakeLists.txt")
    add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/importedcontent)
endif()

qt_add_executable(apptest_button
    main.cpp
)

option(M3_USE_SYMBOLS_SUBSET "Use the Material Symbols subset for the demo" ON)
if(NOT DEFINED Python3_ROOT_DIR AND IS_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/build/fonttools")
    set(Python3_ROOT_DIR "${CMAKE_CURRENT_SOURCE_DIR}/build/fonttools")
endif()
set(test_button_qml_files Main.qml)
set(M3_SYMBOLS_APP_QML_FILES ${test_button_qml_files})
list(TRANSFORM M3_SYMBOLS_APP_QML_FILES PREPEND "${CMAKE_CURRENT_SOURCE_DIR}/")
add_subdirectory(m3)

qt_add_qml_module(apptest_button
    URI test_button
    DEPENDENCIES TARGET m3_ui
    QML_FILES
        ${test_button_qml_files}
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though
set_target_properties(apptest_button PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.apptest_button
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(apptest_button
    PRIVATE Qt6::Quick m3_ui_plugin
)

install(TARGETS apptest_button
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

if(WIN32 AND CMAKE_BUILD_TYPE STREQUAL "Release")
    set_target_properties(apptest_button PROPERTIES
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/../app"
    )

    add_custom_target(test_button_deploy ALL
        COMMAND Qt6::windeployqt --release
            --qmldir "${CMAKE_CURRENT_SOURCE_DIR}"
            --qmlimport "${CMAKE_BINARY_DIR}"
            "$<TARGET_FILE:apptest_button>"
        DEPENDS apptest_button
        VERBATIM
    )
endif()
