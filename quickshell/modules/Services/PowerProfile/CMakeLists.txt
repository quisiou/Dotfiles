# quickshell/modules/Services/PowerProfile/CMakeLists.txt


set_source_files_properties(PowerProfileService.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_target_qml_sources(elysianshell-services
    QML_FILES
        PowerProfileService.qml
)
