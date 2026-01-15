cmake_minimum_required(VERSION 3.16)

project(VitalView VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)

# Find required Qt packages
find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick Network)

# Backend sources
set(BACKEND_SOURCES
    src/backend/VitalSignSimulator.cpp
    src/backend/VitalSignSimulator.h
    src/backend/NetworkManager.cpp
    src/backend/NetworkManager.h
)

# Main executable
qt_add_executable(VitalView
    src/main.cpp
    src/qml.qrc
    ${BACKEND_SOURCES}
)

# Enable QML module for type registration
qt_add_qml_module(VitalView
    URI VitalView
    VERSION 1.0
    QML_FILES
        src/ui/Main.qml
        src/ui/VitalCard.qml
        src/ui/NetworkPanel.qml
    SOURCES
        ${BACKEND_SOURCES}
)

# Link required libraries
target_link_libraries(VitalView PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::Network
)

# Include directories for the backend
target_include_directories(VitalView PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src/backend
)

# Windows-specific settings
if(WIN32)
    set_target_properties(VitalView PROPERTIES
        WIN32_EXECUTABLE ON
    )
endif()

# Install rules (for release packaging)
install(TARGETS VitalView
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
