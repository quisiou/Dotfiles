# quickshell/modules/Services/NetworkStats/CMakeLists.txt


set_source_files_properties(NetworkStatsService.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_target_qml_sources(elysianshell-services
    QML_FILES
        NetworkStatsService.qml
)
