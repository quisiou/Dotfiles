/* quickshell/shell/singletons/services/NetworkService.qml */


pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Networking
import QtQuick

Singleton {
    id: root

    // ── Link state ───────────────────────────────────
    readonly property bool enabled: Networking.wifiEnabled

    function setEnabled(on: bool): void {
        if (connectionType === "ethernet") return
        Networking.wifiEnabled = on
    }

    readonly property var _devices: Networking.devices.values

    // Wired wins over Wi-Fi when both are up
    readonly property var _wired: _devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var _wifi:  _devices.find(d => d.type === DeviceType.Wifi && d.connected)
                               ?? _devices.find(d => d.type === DeviceType.Wifi) ?? null

    readonly property var _activeDevice: _wired ?? (_wifi?.connected ? _wifi : null)

    // "wifi", "ethernet" or "none"
    readonly property string connectionType:
        _wired ? "ethernet" : (_wifi?.connected ? "wifi" : "none")

    readonly property var _network: connectionType === "wifi"
        ? (_wifi.networks.values.find(n => n.connected) ?? null) : null

    readonly property string ssid: _network?.name ?? ""
    readonly property int strength: Math.round((_network?.signalStrength ?? 0) * 100)   // 0-100

    // Name of the SVG for a given signal strength (0-100), see Icons.svg
    function signalIconName(percent: int): string {
        if (percent === 0)  return "network-wireless-acquiring"
        if (percent >= 80)  return "network-wireless-80"
        if (percent >= 60)  return "network-wireless-60"
        if (percent >= 40)  return "network-wireless-40"
        return "network-wireless-20"
    }

    // Name of the SVG for the current connection state
    readonly property string iconName: {
        if (connectionType === "ethernet") return "network-wired"
        if (!enabled)                      return "network-wireless-offline"
        return signalIconName(strength)
    }

    // For the future network list / connect page: wifiDevice.networks.values,
    // wifiDevice.scannerEnabled, network.connect(), network.connectWithPsk(), network.forget() ...
    readonly property var wifiDevice: _wifi

    // ── Wi-Fi list ───────────────────────────────────
    // The UI sets `scanning` while the Wi-Fi block is open; the scan also needs Wi-Fi on.
    property bool scanning: false

    Binding {
        target: root.wifiDevice
        property: "scannerEnabled"
        value: root.scanning && root.enabled
        when: root.wifiDevice !== null
        restoreMode: Binding.RestoreNone
    }

    // Connected first, then saved, then the rest. Inside each group: signal in the same
    // 20% steps as the icons (so rows only move when the icon would change), then by name.
    readonly property var networks: {
        const seen = new Set()
        const list = []
        for (const n of (wifiDevice?.networks.values ?? [])) {
            if (n.name === "" || seen.has(n.name)) continue     // hidden SSIDs, duplicates
            seen.add(n.name)
            list.push(n)
        }
        const tier = n => Math.floor(n.signalStrength * 5)
        return list.sort((a, b) =>
            (Number(b.connected) - Number(a.connected))
            || (Number(b.known) - Number(a.known))
            || (tier(b) - tier(a))
            || a.name.toLowerCase().localeCompare(b.name.toLowerCase()))
    }

    // ── Connecting ───────────────────────────────────
    property var promptFor: null        // network that needs a password first
    property bool wrongPassword: false  // the password we just sent was rejected
    property var failed: null           // network whose last attempt failed
    property var _pending: null
    property bool _sentPsk: false
    property var _eapBusy: null         // network being set up through nmcli
    property string failedReason: ""    // short reason for `failed`, when we have one
    property bool editing: false        // `promptFor` is a saved profile being edited
    property var profile: null          // that profile's saved settings, read from nmcli

    Connections {
        target: root._pending
        ignoreUnknownSignals: true

        function onConnectionFailed(reason) {
            const n = root._pending
            if (!n) return
            console.log("wifi: connection to", n.name, "failed, reason", reason)
            if (reason === ConnectionFailReason.NoSecrets) {
                root.wrongPassword = root._sentPsk       // we already gave one: it was wrong
                root.promptFor = n
            } else {
                root.failed = n
            }
            root._pending = null
        }
        function onConnectedChanged() {
            if (root._pending?.connected) root._pending = null
        }
    }

    function secured(network): bool {
        const s = network?.security
        return s !== WifiSecurityType.Open && s !== WifiSecurityType.Owe
    }

    function canPsk(network): bool {
        const s = network?.security
        return s === WifiSecurityType.WpaPsk || s === WifiSecurityType.Wpa2Psk
            || s === WifiSecurityType.Sae
    }

    function canEap(network): bool {
        const s = network?.security
        return s === WifiSecurityType.WpaEap || s === WifiSecurityType.Wpa2Eap
    }

    function canLeap(network): bool {
        return network?.security === WifiSecurityType.Leap
    }

    // What the UI should ask for: "psk" | "eap" | "leap" | "" (unsupported)
    function promptKind(network): string {
        if (canPsk(network))  return "psk"
        if (canEap(network))  return "eap"
        if (canLeap(network)) return "leap"
        return ""
    }

    // The one action a row click does
    function activate(network): void {
        if (!network) return
        promptFor = null
        failed = null
        failedReason = ""
        wrongPassword = false
        _sentPsk = false

        if (network.savedOnly) { connectSaved(network); return }
        if (network.connected) { network.disconnect(); return }

        // A secured network we have no profile for needs a password first
        if (!network.known && secured(network)) { promptFor = network; return }

        _pending = network
        network.connect()
    }

    function submitPassword(psk: string): void {
        const n = promptFor
        if (!n) return
        promptFor = null
        failed = null
        _sentPsk = true
        _pending = n
        n.connectWithPsk(psk)
    }

    // The inner method lives in a different NetworkManager property depending on the
    // EAP method (and, for TTLS, on the inner method itself): [ property, value ]
    readonly property var _phase2: ({
        peap: {
            mschapv2: ["phase2-auth", "mschapv2"],
            md5:      ["phase2-auth", "md5"],
            gtc:      ["phase2-auth", "gtc"]
        },
        ttls: {
            pap:              ["phase2-auth",    "pap"],
            mschap:           ["phase2-auth",    "mschap"],
            chap:             ["phase2-auth",    "chap"],
            "mschapv2-noeap": ["phase2-auth",    "mschapv2"],
            mschapv2:         ["phase2-autheap", "mschapv2"],
            md5:              ["phase2-autheap", "md5"],
            gtc:              ["phase2-autheap", "gtc"]
        }
    })

    function _path(p: string): string {
        return (p ?? "").startsWith("~/") ? Quickshell.env("HOME") + p.slice(1) : (p ?? "")
    }

    // cfg: { kind: "eap" | "leap", eap, inner, identity, password, anonymous,
    //        ca: "none" | "system" | "file", caPath,
    //        clientCert, privateKey, keyPassword }
    function _nmProps(cfg): var {
        const keepPw = cfg.editing && (cfg.password ?? "") === ""

        if (cfg.kind === "leap") {
            const l = ["wifi-sec.key-mgmt", "ieee8021x", "wifi-sec.auth-alg", "leap",
                       "wifi-sec.leap-username", cfg.identity]
            if (!keepPw) l.push("wifi-sec.leap-password", cfg.password,
                                "wifi-sec.leap-password-flags", "0")
            return l
        }

        const p = ["wifi-sec.key-mgmt", "wpa-eap"]
        const add = (k, v) => p.push("802-1x." + k, v ?? "")

        add("eap", cfg.eap)
        add("identity", cfg.identity)

        if (cfg.eap !== "tls" && !keepPw) {
            add("password", cfg.password)
            add("password-flags", "0")
        }

        if (cfg.eap === "peap" || cfg.eap === "ttls") {
            const [prop, val] = _phase2[cfg.eap][cfg.inner] ?? ["phase2-auth", ""]
            // Always set both, so switching method on an existing profile clears the other
            add("phase2-auth",    prop === "phase2-auth"    ? val : "")
            add("phase2-autheap", prop === "phase2-autheap" ? val : "")
            add("anonymous-identity", cfg.anonymous)
        }

        if (cfg.eap === "tls") {
            add("client-cert", _path(cfg.clientCert))
            add("private-key", _path(cfg.privateKey))
            if (!(cfg.editing && (cfg.keyPassword ?? "") === "")) {
                add("private-key-password", cfg.keyPassword)
                add("private-key-password-flags", "0")
            }
        }

        if (cfg.eap !== "pwd") {
            add("ca-cert", cfg.ca === "file" ? _path(cfg.caPath) : "")
            add("system-ca-certs", cfg.ca === "system" ? "yes" : "no")
        }
        return p
    }

    function submitEnterprise(cfg): void {
        const n = promptFor
        if (!n || _eapBusy || !wifiDevice) return
        cfg.editing = editing               // read before clearing promptFor resets it
        promptFor = null
        failed = null
        failedReason = ""
        wrongPassword = false
        _eapBusy = n

        // Only saved networks have the switch
        const auto = cfg.editing ? ["connection.autoconnect", cfg.autoconnect === false ? "no" : "yes"] : []

        eapProc.command = ["bash", "-c", _eapScript, "_", n.name, wifiDevice.name,
                           n.savedOnly ? "save" : "up"].concat(_nmProps(cfg)).concat(auto)
        eapProc.running = true
    }

    // psk: "" keeps the saved password
    function savePsk(psk: string, autoconnect: bool): void {
        const n = promptFor
        if (!n || _eapBusy || !wifiDevice) return
        promptFor = null
        failed = null
        failedReason = ""
        wrongPassword = false
        _eapBusy = n

        const props = ["connection.autoconnect", autoconnect ? "yes" : "no"]
        if (psk !== "") props.push("wifi-sec.psk", psk, "wifi-sec.psk-flags", "0")

        const mode = (n.savedOnly || psk === "") ? "save" : "up"
        eapProc.command = ["bash", "-c", _eapScript, "_", n.name, wifiDevice.name, mode].concat(props)
        eapProc.running = true
    }

    // Updates the profile if one with this name exists (e.g. made in nmtui), otherwise creates
    // it. Mode "up" then connects; mode "save" only stores it (network out of range).
    readonly property string _eapScript: `
        ssid=$1; ifname=$2; mode=$3; shift 3
        if nmcli connection show id "$ssid" >/dev/null 2>&1; then
            nmcli connection modify id "$ssid" "$@" || exit 1
        else
            nmcli connection add type wifi con-name "$ssid" ifname "$ifname" ssid "$ssid" "$@" || exit 1
        fi
        [ "$mode" = "save" ] && exit 0
        nmcli connection up id "$ssid" ifname "$ifname"
    `

    Process {
        id: eapProc
        stderr: StdioCollector { id: eapErr }
        onExited: code => {
            const n = root._eapBusy
            root._eapBusy = null
            if (code === 0) { root.refreshSaved(); return }
            if (!n) return
            const msg = eapErr.text.trim().split("\n").pop()
            console.log("wifi: enterprise connect to", n.name, "failed:", msg)
            root.failedReason = /secrets|supplicant|authentication|802-1x/i.test(msg)
                ? (root.promptKind(n) === "psk" ? "Wrong password" : "Wrong username or password")
                : ""
            root.failed = n
        }
    }

    // ── Adding a network by hand (hidden, or not in range) ──
    property bool adding: false         // the "Add network…" form is open
    property bool addBusy: false
    property string addError: ""

    function startAdd(): void {
        promptFor = null
        failed = null
        failedReason = ""
        wrongPassword = false
        addError = ""
        adding = true
    }

    function cancelAdd(): void {
        adding = false
        addError = ""
    }

    // cfg: { ssid, sec: "open" | "wpa2" | "wpa3" | "eap", hidden, password, ...enterprise fields }
    function _addProps(cfg): var {
        const p = ["802-11-wireless.hidden", cfg.hidden ? "yes" : "no"]
        switch (cfg.sec) {
        case "wpa2":
            return p.concat(["wifi-sec.key-mgmt", "wpa-psk",
                             "wifi-sec.psk", cfg.password, "wifi-sec.psk-flags", "0"])
        case "wpa3":
            return p.concat(["wifi-sec.key-mgmt", "sae",
                             "wifi-sec.psk", cfg.password, "wifi-sec.psk-flags", "0"])
        case "eap":
            return p.concat(_nmProps(cfg))
        default:
            return p
        }
    }

    function addNetwork(cfg): void {
        if (addBusy || !wifiDevice) return
        addError = ""
        addBusy = true
        addProc.command = ["bash", "-c", _addScript, "_", cfg.ssid, wifiDevice.name]
                          .concat(_addProps(cfg))
        addProc.running = true
    }

    // Creates the profile and connects. If connecting fails, the new profile is removed again,
    // so a typo doesn't leave a broken saved network behind.
    readonly property string _addScript: `
        ssid=$1; ifname=$2; shift 2
        if nmcli connection show id "$ssid" >/dev/null 2>&1; then
            echo "already exists" >&2
            exit 3
        fi
        nmcli connection add type wifi con-name "$ssid" ifname "$ifname" ssid "$ssid" "$@" || exit 1
        nmcli -w 30 connection up id "$ssid" ifname "$ifname" && exit 0
        nmcli connection delete id "$ssid" >/dev/null 2>&1
        exit 1
    `

    Process {
        id: addProc
        stderr: StdioCollector { id: addErr }
        onExited: code => {
            root.addBusy = false
            if (code === 0) { root.adding = false; root.addError = ""; root.refreshSaved(); return }

            const lines = addErr.text.trim().split("\n")
            const msg = lines[lines.length - 1] ?? ""
            console.log("wifi: adding network failed:", msg)

            if (code === 3)
                root.addError = "A saved network with this name already exists."
            else if (/secrets|supplicant|authentication|802-1x|password|psk/i.test(msg))
                root.addError = "Couldn’t sign in. Check the password or credentials."
            else if (/not available|no suitable|not found|took too long|timed out|timeout/i.test(msg))
                root.addError = "Network not found. Check the name, or move closer."
            else
                root.addError = "Couldn’t connect."
        }
    }

    // ── Saved profiles (including the ones out of range, and hidden ones) ──
    // One stable object per profile, shaped like a network, so the existing forms work on it
    property var savedProfiles: []
    property var _savedCache: ({})
    property var _upBusy: null

    function refreshSaved(): void {
        if (!savedProc.running) savedProc.running = true
    }

    function _securityOf(keyMgmt: string, authAlg: string): int {
        switch (keyMgmt) {
        case "":          return WifiSecurityType.Open
        case "owe":       return WifiSecurityType.Owe
        case "none":      return WifiSecurityType.StaticWep
        case "wpa-psk":   return WifiSecurityType.Wpa2Psk
        case "sae":       return WifiSecurityType.Sae
        case "wpa-eap":   return WifiSecurityType.Wpa2Eap
        case "ieee8021x": return authAlg === "leap" ? WifiSecurityType.Leap
                                                    : WifiSecurityType.DynamicWep
        default:          return WifiSecurityType.Unknown
        }
    }

    function _applySaved(text: string): void {
        const cache = _savedCache
        const seen = {}
        const list = []

        for (const line of text.split("\n")) {
            if (line === "") continue
            const f = line.split("\t").map(v => v === "--" ? "" : v)
            const uuid = f[0]
            if (!uuid) continue

            let o = cache[uuid]
            if (!o) {
                o = { uuid: uuid, savedOnly: true, known: true, connected: false,
                      stateChanging: false, signalStrength: 0 }
                cache[uuid] = o
            }
            o.name = f[1]
            o.ssid = f[2] !== "" ? f[2] : f[1]
            o.hidden = f[3] === "yes"
            o.security = _securityOf(f[4], f[5])
            list.push(o)
            seen[uuid] = true
        }
        for (const k of Object.keys(cache))
            if (!seen[k]) delete cache[k]

        savedProfiles = list
    }

    readonly property string _savedScript: `
        nmcli -t -f UUID,TYPE connection show | while IFS=: read -r uuid type; do
            [ "$type" = "wifi" ] || [ "$type" = "802-11-wireless" ] || continue
            mapfile -t f < <(nmcli -t -e no -g connection.id,802-11-wireless.ssid,802-11-wireless.hidden,802-11-wireless-security.key-mgmt,802-11-wireless-security.auth-alg connection show uuid "$uuid")
            printf '%s\\t%s\\t%s\\t%s\\t%s\\t%s\\n' "$uuid" "\${f[0]}" "\${f[1]}" "\${f[2]}" "\${f[3]}" "\${f[4]}"
        done
    `

    Process {
        id: savedProc
        command: ["bash", "-c", root._savedScript]
        stdout: StdioCollector {
            onStreamFinished: root._applySaved(text)
        }
    }

    // Click on a saved network that isn't in the scan: try to connect through nmcli
    function connectSaved(network): void {
        if (_upBusy || !network) return
        failed = null
        failedReason = ""
        _upBusy = network
        upProc.command = ["nmcli", "-w", "15", "connection", "up", "uuid", network.uuid]
        upProc.running = true
    }

    Process {
        id: upProc
        stderr: StdioCollector { id: upErr }
        onExited: code => {
            const n = root._upBusy
            root._upBusy = null
            if (!n || code === 0) return
            root.failedReason = /secrets|supplicant|authentication|802-1x/i.test(upErr.text)
                ? "Wrong credentials" : "Not in range"
            root.failed = n
        }
    }

    Process {
        id: delProc
        onExited: root.refreshSaved()
    }

    Timer {
        id: refreshLater
        interval: 1000
        onTriggered: root.refreshSaved()
    }

    // ── Editing a saved profile ──────────────────────
    function edit(network): void {
        if (!network) return
        failed = null
        failedReason = ""
        wrongPassword = false
        profile = null
        editing = network.known
        promptFor = network
        if (network.known) {
            readProc.command = ["nmcli", "-t", "-s", "connection", "show", "id", network.name]
            readProc.running = true
        }
    }

    // Closing the form always ends edit mode; opening one closes the "Add network" form
    onPromptForChanged: {
        if (promptFor) adding = false
        else { editing = false; profile = null }
    }

    // "802-1x.eap:ttls" lines -> { "802-1x.eap": "ttls" }
    function _parseProfile(text: string): var {
        const out = {}
        for (const line of text.split("\n")) {
            const i = line.indexOf(":")
            if (i < 0) continue
            const v = line.slice(i + 1).replace(/\\(.)/g, "$1")     // terse mode escapes : and \
            out[line.slice(0, i)] = (v === "--") ? "" : v
        }
        return out
    }

    // NetworkManager properties -> the form's fields (the reverse of _nmProps)
    function _formFromProfile(p): var {
        const sec = "802-11-wireless-security."
        const strip = s => (s ?? "").replace(/^file:\/\//, "")

        const eap = (p["802-1x.eap"] ?? "").split(",")[0]
        const p2  = p["802-1x.phase2-auth"] ?? ""
        const p2e = p["802-1x.phase2-autheap"] ?? ""

        let inner = ""
        if (eap === "ttls")      inner = p2e !== "" ? p2e : (p2 === "mschapv2" ? "mschapv2-noeap" : p2)
        else if (eap === "peap") inner = p2 !== "" ? p2 : p2e

        const caPath = strip(p["802-1x.ca-cert"])
        return {
            eap: eap,
            inner: inner,
            identity: p["802-1x.identity"] || p[sec + "leap-username"] || "",
            password: p["802-1x.password"] || p[sec + "leap-password"] || "",
            anonymous: p["802-1x.anonymous-identity"] ?? "",
            ca: caPath !== "" ? "file" : (p["802-1x.system-ca-certs"] === "yes" ? "system" : "none"),
            caPath: caPath,
            clientCert: strip(p["802-1x.client-cert"]),
            privateKey: strip(p["802-1x.private-key"]),
            keyPassword: p["802-1x.private-key-password"] ?? "",
            psk: p[sec + "psk"] ?? "",
            autoconnect: p["connection.autoconnect"] !== "no"
        }
    }

    Process {
        id: readProc
        stdout: StdioCollector {
            onStreamFinished: {
                if (root.editing) root.profile = root._formFromProfile(root._parseProfile(text))
            }
        }
    }

    function cancelPrompt(): void {
        promptFor = null
        wrongPassword = false
    }

    function forget(network): void {
        if (!network) return
        if (promptFor === network) promptFor = null
        if (network.savedOnly) {
            delProc.command = ["nmcli", "connection", "delete", "uuid", network.uuid]
            delProc.running = true
            return
        }
        network.forget()
        refreshLater.restart()
    }

    function qualityOf(strength: real): string {
        return strength >= 0.8 ? "Excellent" : strength >= 0.6 ? "Good"
             : strength >= 0.4 ? "Fair" : "Weak"
    }

    function workingOf(network): bool {
        return !!network && (network.stateChanging || _eapBusy === network || _upBusy === network)
    }

    // One line of status for a row
    function statusOf(network): string {
        if (!network) return ""
        if (_eapBusy === network || _upBusy === network) return "Connecting…"
        if (network.stateChanging) return network.connected ? "Disconnecting…" : "Connecting…"
        if (promptFor === network) {
            if (editing) return "Editing"
            switch (promptKind(network)) {
            case "psk":  return wrongPassword ? "Wrong password" : "Password required"
            case "eap":
            case "leap": return wrongPassword ? "Wrong credentials" : "Sign-in required"
            default:     return "Not supported"
            }
        }
        if (failed === network) return failedReason !== "" ? failedReason : "Couldn't connect"
        if (network.savedOnly) return network.hidden ? "Out of range · Hidden" : "Out of range"
        if (network.connected) return "Connected · " + qualityOf(network.signalStrength)
        if (network.known) return "Saved"
        return secured(network) ? "Secured" : "Open"
    }

    // ── Link speed (kbit/s) ──────────────────────────
    // Ethernet: from Quickshell. Wi-Fi: not in the API, sampled with `iw` while `active`.
    property int _wifiBitrate: 0
    readonly property int bitrate: connectionType === "ethernet"
        ? (_wired?.linkSpeed ?? 0) * 1000
        : _wifiBitrate

    // ── Traffic stats (only while `active`) ──────────
    property bool active: false

    readonly property string iface: _activeDevice?.name ?? ""
    property string ipAddress: ""

    property real rxRate: 0                     // bytes/s
    property real txRate: 0
    property var rxHistory: []                  // bytes/s, oldest first
    property var txHistory: []
    readonly property int historySize: 40       // seconds of graph

    property real _lastRx: -1
    property real _lastTx: -1
    property real _lastTime: 0
    property int _tick: 0

    // [ "12.4", "Mb/s" ]
    function rateParts(bytesPerSec: real): var {
        const bits = bytesPerSec * 8
        if (bits >= 1e9) return [(bits / 1e9).toFixed(2), "Gb/s"]
        if (bits >= 1e6) return [(bits / 1e6).toFixed(1), "Mb/s"]
        return [(bits / 1e3).toFixed(0), "kb/s"]
    }

    function _reset() {
        rxRate = 0
        txRate = 0
        rxHistory = []
        txHistory = []
        _lastRx = -1
        _lastTx = -1
        _tick = 0
        _wifiBitrate = 0
    }

    function _runAddr() {
        addr.command = ["ip", "-j", "-4", "addr", "show", "dev", iface]
        addr.running = true
    }

    function _runLink() {
        link.command = ["iw", "dev", iface, "link"]
        link.running = true
    }

    function _sampleNow() {
        if (iface === "") return
        dev.running = true
        _runAddr()
        if (connectionType === "wifi") _runLink()
    }

    onActiveChanged: {
        if (active) { _reset(); _sampleNow() }
    }

    onIfaceChanged: {
        // new device: restart the baseline
        _lastRx = -1
        rxRate = 0
        txRate = 0
        ipAddress = ""
        _wifiBitrate = 0
        if (active) _sampleNow()
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.active && root.iface !== ""
        onTriggered: {
            root._tick++
            dev.running = true
            if (root._tick % 10 === 0) root._runAddr()                                  // DHCP renewals
            if (root._tick % 5 === 0 && root.connectionType === "wifi") root._runLink() // rate adaptation
        }
    }

    // `ip -j -4 addr show dev wlan0` -> [{ "addr_info": [{ "local": "192.168.1.42", ... }] }]
    Process {
        id: addr
        stdout: StdioCollector {
            onStreamFinished: {
                try { root.ipAddress = JSON.parse(text)[0]?.addr_info?.[0]?.local ?? "" }
                catch (e) { root.ipAddress = "" }
            }
        }
    }

    // `iw dev wlan0 link` -> "... tx bitrate: 866.7 MBit/s ..."
    Process {
        id: link
        stdout: StdioCollector {
            onStreamFinished: {
                const m = text.match(/tx bitrate:\s*([\d.]+)\s*MBit\/s/)
                root._wifiBitrate = m ? Math.round(parseFloat(m[1]) * 1000) : 0
            }
        }
    }

    Process {
        id: dev
        command: ["cat", "/proc/net/dev"]
        stdout: StdioCollector {
            onStreamFinished: {
                const line = text.split("\n").find(l => l.trim().startsWith(root.iface + ":"))
                if (!line) return

                const f = line.split(":")[1].trim().split(/\s+/)
                const rx = Number(f[0])
                const tx = Number(f[8])
                const now = Date.now()

                if (root._lastRx >= 0) {
                    const dt = (now - root._lastTime) / 1000
                    if (dt > 0) {
                        root.rxRate = Math.max(0, (rx - root._lastRx) / dt)
                        root.txRate = Math.max(0, (tx - root._lastTx) / dt)
                        root.rxHistory = root.rxHistory.concat([root.rxRate]).slice(-root.historySize)
                        root.txHistory = root.txHistory.concat([root.txRate]).slice(-root.historySize)
                    }
                }

                root._lastRx = rx
                root._lastTx = tx
                root._lastTime = now
            }
        }
    }
}
