pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Eclipse.Config
import qs.services as S
import qs.i18n
// camada Eclipse — adaptador escrito à mão (ferramentas/portar-widgets.py não sobrescreve).
// O clima do Eclipse (services/Weather.qml, Open-Meteo) no formato dos widgets do ii
// (códigos WWO, textos com unidade).
Singleton {
    id: root

    // mesma unidade do clima do Eclipse (Nexus › Idioma e região)
    readonly property bool useUSCS: Number(Units.resolveTempUnit(GlobalConfig.services.weatherUnits)) === TemperatureUnit.Fahrenheit
    readonly property bool forecastLoading: !S.Weather.cc
    readonly property var data: {
        const c = S.Weather.cc;
        if (!c)
            return { uv: 0, humidity: "0%", sunrise: "--:--", sunset: "--:--", windDir: "N", wCode: 113, wDesc: "", city: S.Weather.city || "", wind: "0 km/h", precip: "0 mm", visib: "", press: "", temp: "--", tempFeelsLike: "--", lastRefresh: "" };
        const w = wmoToWwo(c.weatherCode);
        const t = v => root.useUSCS ? `${Math.round(v * 9 / 5 + 32)}°F` : `${Math.round(v)}°C`;
        return {
            uv: 0,
            humidity: `${c.humidity}%`,
            sunrise: S.Weather.sunrise,
            sunset: S.Weather.sunset,
            windDir: "",
            wCode: w,
            wDesc: getWeatherDescription(w),
            city: S.Weather.city,
            wind: root.useUSCS ? `${Math.round(c.windSpeed * 0.621371)} mph` : `${Math.round(c.windSpeed)} km/h`,
            precip: "",
            visib: "",
            press: "",
            temp: t(c.tempC),
            tempFeelsLike: t(c.feelsLikeC),
            lastRefresh: ""
        };
    }
    readonly property var forecastData: S.Weather.forecast.map(f => ({
                date: f.date.replace(/\//g, "-"),
                maxC: Math.round(f.maxTempC),
                minC: Math.round(f.minTempC),
                maxF: f.maxTempF,
                minF: f.minTempF,
                code: wmoToWwo(f.weatherCode)
            }))
    readonly property var hourlyData: S.Weather.hourlyForecast.filter((h, i) => i % 3 === 0).slice(0, 16).map(h => ({
                time: String(h.hour * 100),
                tempC: String(h.tempC),
                tempF: String(Math.round(h.tempC * 9 / 5 + 32)),
                code: String(wmoToWwo(h.weatherCode))
            }))

    // sem a barra/painel do Eclipse pedirem o clima, ninguém chamava reload(): widgets ficavam em "--"
    Component.onCompleted: if (!S.Weather.cc)
        S.Weather.reload()

    function getData(force: bool): void {
        S.Weather.reload();
    }

    function wmoToWwo(wmo) {
        if (wmo === 0 || wmo === 1) return 113; // Clear
        if (wmo === 2) return 116; // Partly Cloudy
        if (wmo === 3) return 122; // Overcast
        if (wmo === 45 || wmo === 48) return 248; // Fog
        if (wmo === 51 || wmo === 53 || wmo === 55) return 266; // Drizzle
        if (wmo === 56 || wmo === 57) return 284; // Freezing Drizzle
        if (wmo === 61 || wmo === 63 || wmo === 65) return 296; // Rain
        if (wmo === 66 || wmo === 67) return 311; // Freezing Rain
        if (wmo === 71 || wmo === 73 || wmo === 75 || wmo === 77) return 332; // Snow
        if (wmo === 80 || wmo === 81 || wmo === 82) return 353; // Rain Showers
        if (wmo === 85 || wmo === 86) return 368; // Snow Showers
        if (wmo === 95) return 386; // Thunderstorm
        if (wmo === 96 || wmo === 99) return 389; // Thunderstorm with hail
        return 113;
    }

    function getWeatherDescription(code) {
        const codeInt = parseInt(code);
        const descriptions = {
            "113": Tr.tr("Clear"),
            "116": Tr.tr("Partly Cloudy"),
            "119": Tr.tr("Cloudy"),
            "122": Tr.tr("Overcast"),
            "143": Tr.tr("Mist"),
            "176": Tr.tr("Patchy Rain"),
            "200": Tr.tr("Thundery Outbreaks"),
            "248": Tr.tr("Fog"),
            "266": Tr.tr("Light Drizzle"),
            "296": Tr.tr("Light Rain"),
            "302": Tr.tr("Moderate Rain"),
            "308": Tr.tr("Heavy Rain"),
            "326": Tr.tr("Light Snow"),
            "332": Tr.tr("Moderate Snow"),
            "338": Tr.tr("Heavy Snow"),
            "353": Tr.tr("Light Rain Shower"),
            "389": Tr.tr("Heavy Rain with Thunder")
        };

        if (descriptions[code]) {
            return Translation.tr(descriptions[code]);
        }

        let keys = Object.keys(descriptions).map(Number).sort((a, b) => a - b);
        let bestMatch = keys[0];

        for (let i = 0; i < keys.length; i++) {
            if (codeInt >= keys[i]) {
                bestMatch = keys[i];
            } else {
                break;
            }
        }

        return Translation.tr(descriptions[bestMatch.toString()] || "Unknown");
    }

}
