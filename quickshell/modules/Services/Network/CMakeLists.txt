# quickshell/modules/Services/Network/CMakeLists.txt


set_source_files_properties(NetworkService.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_target_qml_sources(elysianshell-services
    QML_FILES
    NetworkService.qml
)
