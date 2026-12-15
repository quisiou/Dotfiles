# quickshell/modules/Services/NightLight/CMakeLists.txt


set_source_files_properties(NightLightService.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_target_qml_sources(elysianshell-services
    QML_FILES
        NightLightService.qml
)
