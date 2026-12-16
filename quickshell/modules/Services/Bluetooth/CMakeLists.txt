# quickshell/modules/Services/Bluetooth/CMakeLists.txt


set_source_files_properties(BluetoothService.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_target_qml_sources(elysianshell-services
    QML_FILES
        BluetoothService.qml
)
