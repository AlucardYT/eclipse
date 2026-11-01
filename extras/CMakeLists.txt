# Version
add_executable(version version.cpp)
target_compile_definitions(version PRIVATE
    PROJECT_NAME="${PROJECT_NAME}"
    VERSION="${VERSION}"
    GIT_REVISION="${GIT_REVISION}"
    DISTRIBUTOR="${DISTRIBUTOR}"
)
install(TARGETS version DESTINATION "${INSTALL_LIBDIR}")

# Teclado virtual: eclipse-osk (input method do Wayland + teclado virtual), em C
enable_language(C)
find_package(PkgConfig REQUIRED)
pkg_check_modules(OSK REQUIRED IMPORTED_TARGET wayland-client xkbcommon)
find_program(WAYLAND_SCANNER wayland-scanner REQUIRED)
set(OSK_DIR "${CMAKE_SOURCE_DIR}/osk")
set(OSK_GEN "${CMAKE_CURRENT_BINARY_DIR}/osk")
set(OSK_SOURCES "${OSK_DIR}/eclipse-osk.c")
foreach(proto input-method-unstable-v2 virtual-keyboard-unstable-v1)
    set(xml "${OSK_DIR}/protocol/${proto}.xml")
    add_custom_command(
        OUTPUT "${OSK_GEN}/${proto}-client-protocol.h" "${OSK_GEN}/${proto}-protocol.c"
        COMMAND ${CMAKE_COMMAND} -E make_directory "${OSK_GEN}"
        COMMAND ${WAYLAND_SCANNER} client-header "${xml}" "${OSK_GEN}/${proto}-client-protocol.h"
        COMMAND ${WAYLAND_SCANNER} private-code "${xml}" "${OSK_GEN}/${proto}-protocol.c"
        DEPENDS "${xml}"
    )
    list(APPEND OSK_SOURCES "${OSK_GEN}/${proto}-client-protocol.h" "${OSK_GEN}/${proto}-protocol.c")
endforeach()
add_executable(eclipse-osk ${OSK_SOURCES})
# as flags globais são de C++
set_property(TARGET eclipse-osk PROPERTY COMPILE_OPTIONS -Wall -Wextra)
set_property(TARGET eclipse-osk PROPERTY RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/bin")
target_include_directories(eclipse-osk PRIVATE "${OSK_GEN}")
target_link_libraries(eclipse-osk PRIVATE PkgConfig::OSK)
install(TARGETS eclipse-osk DESTINATION "${CMAKE_INSTALL_BINDIR}")
