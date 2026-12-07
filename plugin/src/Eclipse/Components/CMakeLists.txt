qml_module(eclipse-components
    URI Eclipse.Components
    SOURCES
        animatedrepeater.cpp
        lazylistview.cpp
        wavyline.cpp
        buttonrow.cpp
        circularindicatormanager.cpp
        linearindicatormanager.cpp
        sparklineitem.cpp
        visualiserbars.cpp
        visualiserview.cpp
    LIBRARIES
        Qt::Gui
        Qt::Quick
        eclipse-core
    DEPENDENCIES
        Eclipse
)

qt_add_shaders(eclipse-components "component_shaders"
    BATCHABLE OPTIMIZED NOHLSL NOMSL
    GLSL "300es,330"
    PREFIX "/"
    FILES
        shaders/visualiser.frag
        shaders/visualiser.vert
        shaders/visualiser_aurora.frag
        shaders/visualiser_bars.frag
        shaders/visualiser_wave.frag
        shaders/visualiser_dots.frag
        shaders/visualiser_glow.frag
)

