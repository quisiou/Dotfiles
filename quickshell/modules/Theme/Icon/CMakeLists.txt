# quickshell/modules/Theme/Icon/CMakeLists.txt


set_source_files_properties(Icons.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_target_qml_sources(elysianshell-theme
    QML_FILES
        Icons.qml
)
