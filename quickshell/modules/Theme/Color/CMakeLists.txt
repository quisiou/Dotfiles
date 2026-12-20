# quickshell/modules/Theme/Color/CMakeLists.txt


set_source_files_properties(Colors.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_target_qml_sources(elysianshell-theme
    QML_FILES
        Colors.qml
)
