#pragma once

#include <qobject.h>
#include <qqmlintegration.h>

namespace eclipse::config {

#define ENUM(Name, ...)                                                                                                \
    namespace Name {                                                                                                   \
                                                                                                                       \
    Q_NAMESPACE                                                                                                        \
    QML_ELEMENT                                                                                                        \
                                                                                                                       \
    enum Enum : quint8 {                                                                                               \
        __VA_ARGS__                                                                                                    \
    };                                                                                                                 \
    Q_ENUM_NS(Enum)                                                                                                    \
                                                                                                                       \
    };

ENUM(BarWorkspaceDisplay, Shapes, Text, Icons)
ENUM(BarWorkspaceCapitalisation, Preserve, Upper, Lower)
// Boidu e LyricsPlus vêm do serviço de lyrics portado de vacuited/shell @ e5265642 (GPL-3.0).
// Ficam no fim para não mudar o valor numérico dos existentes (o menu do Nexus usa a posição).
ENUM(LyricsBackend, Auto, Local, LRCLIB, NetEase, Boidu, LyricsPlus)
ENUM(GpuType, Auto, Nvidia, Generic, None)
ENUM(NotifsFullscreen, On, Off)
ENUM(TemperatureUnit, Auto, Celsius, Fahrenheit, Kelvin)
ENUM(DataUnit, Binary, Decimal)
ENUM(ClockFormat, Auto, TwelveHour, TwentyFourHour)

#undef ENUM

}
