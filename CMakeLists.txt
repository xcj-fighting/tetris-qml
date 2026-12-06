cmake_minimum_required(VERSION 3.16)

project(tetris-qml VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick QuickControls2 Multimedia)

qt_standard_project_setup()

qt_add_executable(apptetris-qml
    main.cpp
)

qt_add_qml_module(apptetris-qml
    URI Tetris
    VERSION 1.0

    SOURCES
        core/Piece.h
        core/Piece.cpp
        core/Board.h
        core/Board.cpp
        core/GameManager.h
        core/GameManager.cpp

    QML_FILES
        qml/BackgroundGenerator.qml
        qml/Block.qml
        qml/Dinologo.qml
        qml/GameBoard.qml
        qml/GameButton.qml
        qml/GameInfoPanel.qml
        qml/Main.qml

    RESOURCES
        resources/images/background.png
        resources/images/tetris-sprite.png
        resources/sounds/move.wav
        resources/sounds/rotate.wav
        resources/sounds/drop.wav
        resources/sounds/clear.wav
        resources/sounds/start.wav
        resources/sounds/game-over.wav
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(apptetris-qml PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.apptetris-qml
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(apptetris-qml
    PRIVATE Qt6::Quick Qt6::QuickControls2 Qt6::Multimedia
)

include(GNUInstallDirs)
install(TARGETS apptetris-qml
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
