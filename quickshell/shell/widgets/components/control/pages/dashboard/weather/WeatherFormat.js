/* quickshell/shell/widgets/components/control/pages/dashboard/weather/WeatherFormat.js */


.pragma library

// Pure formatting helpers for the weather panel (no state, no imports)

function clamp01(v) { return Math.max(0, Math.min(1, v)) }

function hhmm(iso) { return iso ? String(iso).slice(11, 16) : "—" }

function minutesOf(iso) {
    return iso ? Number(String(iso).slice(11, 13)) * 60 + Number(String(iso).slice(14, 16)) : -1
}

function compassName(deg) {
    const names = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
    return names[Math.round(deg / 45) % 8]
}

function uvLabel(v) {
    if (v < 3) return "low"
    if (v < 6) return "moderate"
    if (v < 8) return "high"
    if (v < 11) return "very high"
    return "extreme"
}

function visibilityLabel(km) {
    if (km >= 20) return "Excellent"
    if (km >= 10) return "Good"
    if (km >= 4) return "Moderate"
    return "Poor"
}

function pressureLabel(hpa) {
    if (hpa >= 1020) return "High"
    if (hpa >= 1010) return "Normal"
    return "Low"
}

function moonName(p) {
    if (p < 0.03 || p > 0.97) return "New moon"
    if (p < 0.22) return "Waxing crescent"
    if (p < 0.28) return "First quarter"
    if (p < 0.47) return "Waxing gibbous"
    if (p < 0.53) return "Full moon"
    if (p < 0.72) return "Waning gibbous"
    if (p < 0.78) return "Last quarter"
    return "Waning crescent"
}

function duration(sec) {
    const h = Math.floor(sec / 3600)
    const m = Math.round((sec % 3600) / 60)
    return h + " h " + m + " m"
}
