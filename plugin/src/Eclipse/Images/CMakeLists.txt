qml_module(eclipse-images
    URI Eclipse.Images
    SOURCES
        cachingimageprovider.cpp
        cachingimageprovider.hpp
        imagecacher.cpp
        imagecacher.hpp
        imageanalyser.cpp
        iutils.cpp
        iutils.hpp
    LIBRARIES
        Qt::Gui
        Qt::Quick
        Qt::Concurrent
)
