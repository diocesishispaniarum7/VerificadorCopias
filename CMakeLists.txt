cmake_minimum_required(VERSION 3.16)

project(VerificadorCopias
    VERSION 2.0.0
    DESCRIPTION "Comprueba que una copia de seguridad esté completa y sea válida"
    LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 6.3 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
    Concurrent
    LinguistTools)

qt_standard_project_setup()

qt_add_executable(VerificadorCopias
    src/main.cpp
    src/appinfo.h
    src/resultadosmodelo.cpp
    src/comparador.cpp
    src/verificador.cpp
    src/sistemas.cpp
    src/traduccion.cpp
    src/traduccion.h
    resources.qrc
)

# qt_add_translations no maneja bien las rutas con espacios (la carpeta del
# proyecto es «Default Project»), ya que genera comandos de lrelease con rutas
# troceadas. Por eso se compila el .qm y se inserta en los recursos a mano.
set(TRAD_ES_TS "${CMAKE_CURRENT_SOURCE_DIR}/translations/VerificadorCopias_es.ts")
set(TRAD_ES_QM "${CMAKE_CURRENT_BINARY_DIR}/VerificadorCopias_es.qm")

add_custom_command(
    OUTPUT "${TRAD_ES_QM}"
    COMMAND Qt6::lrelease "${TRAD_ES_TS}" -qm "${TRAD_ES_QM}"
    DEPENDS "${TRAD_ES_TS}"
    COMMENT "Compiling Spanish translation"
    VERBATIM)

set_source_files_properties("${TRAD_ES_QM}" PROPERTIES GENERATED TRUE)

qt_add_resources(VerificadorCopias "traducciones"
    PREFIX "/i18n"
    BASE "${CMAKE_CURRENT_BINARY_DIR}"
    FILES "${TRAD_ES_QM}")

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
