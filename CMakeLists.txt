cmake_minimum_required(VERSION 3.16)

project(VerificadorCopias
    VERSION 1.0.0
    DESCRIPTION "Comprueba que una copia de seguridad esté completa y sea válida"
    LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.2 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    Concurrent)

qt_standard_project_setup()

qt_add_executable(VerificadorCopias
    src/main.cpp
    src/appinfo.h
    src/resultadosmodelo.cpp
    src/comparador.cpp
    src/verificador.cpp
    src/sistemas.cpp
    resources.qrc
)

target_include_directories(VerificadorCopias PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src)

target_link_libraries(VerificadorCopias PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Concurrent)

target_compile_definitions(VerificadorCopias PRIVATE
    VERIFICADOR_VERSION="${PROJECT_VERSION}")

if(WIN32)
    enable_language(RC)
    # El icono del ejecutable se usa también para los accesos directos.
    # Se usa una ruta absoluta entrecomillada para que funcione con MinGW
    # aunque el directorio del proyecto contenga espacios.
    set(APP_ICON_RC_PATH "${CMAKE_CURRENT_SOURCE_DIR}/packaging/icon.ico")
    configure_file("${CMAKE_CURRENT_SOURCE_DIR}/packaging/app.rc.in"
                   "${CMAKE_CURRENT_BINARY_DIR}/verificadorcopias.rc" @ONLY)
    target_sources(VerificadorCopias PRIVATE
                   "${CMAKE_CURRENT_BINARY_DIR}/verificadorcopias.rc")
endif()

set_target_properties(VerificadorCopias PROPERTIES
    WIN32_EXECUTABLE $<BOOL:${WIN32}>
    MACOSX_BUNDLE FALSE)

include(GNUInstallDirs)
install(TARGETS VerificadorCopias
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})
