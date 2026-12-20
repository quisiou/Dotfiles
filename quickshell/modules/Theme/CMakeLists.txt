# quickshell/modules/Theme/CMakeLists.txt


qt_add_library(elysianshell-theme SHARED)

qt_add_qml_module(elysianshell-theme
    URI ElysianShell.Theme
    VERSION 1.0
)

add_subdirectory(Color)
# add_subdirectory(Icon)

target_link_libraries(elysianshell-theme PRIVATE
    Qt6::Core
    Qt6::Quick
)
