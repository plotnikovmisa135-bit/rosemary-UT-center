cmake_minimum_required(VERSION 3.5)
project(rosemary-ut-center LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt5Core REQUIRED)
find_package(Qt5Gui REQUIRED)
find_package(Qt5Qml REQUIRED)
find_package(Qt5Quick REQUIRED)
find_package(Qt5Network REQUIRED)

add_executable(rosemary-ut-center
    src/main.cpp
    src/bridgeclient.cpp
    src/bridgeclient.h
    src/controllerlearner.cpp
    src/controllerlearner.h
    src/qml.qrc
)

target_link_libraries(rosemary-ut-center
    Qt5::Core
    Qt5::Gui
    Qt5::Qml
    Qt5::Quick
    Qt5::Network
)

# Clickable expects the manifest and hook files in the install root.
install(FILES
    manifest.json
    rosemary-ut-center.desktop
    rosemary-ut-center.apparmor
    DESTINATION .
)

# Keep the executable in Clickable's architecture-specific app PATH.
install(TARGETS rosemary-ut-center
    RUNTIME DESTINATION lib/$ENV{ARCH_TRIPLET}/bin
)

install(FILES assets/rosemary-ut-center.svg
    DESTINATION assets
)

# Privileged bridge: shipped inside the package and installed once by the
# device owner with bridge/install-bridge.sh (see README).
install(PROGRAMS
    bridge/install-bridge.sh
    bridge/rosemary-bridge
    DESTINATION bridge
)
install(FILES bridge/rosemary-bridge.conf
    DESTINATION bridge
)

# Read-only controller learning prototype, shipped for manual testing.
install(PROGRAMS
    tools/controller-learn.py
    DESTINATION share/rosemary-ut-center/tools
)
