# TODO
## Tasks
- [x] 1. Check for leaked watcher processes on reload/restart (wl-paste, inotifywait, rfkill)
- [x] 2. Timer/process audit: NetworkService 1 s x2, MediaService 1 s, Volume 250 ms,
         Brightness 40 ms, SystemInfoService 6 always-on processes
- [x] 3. Move page-specific widgets out of widgets/base/ into pages/<page>/
         (WeatherMenu, WeatherScene, SystemInfoMenu, Calendar, ClipboardLog,
         NotificationLog, NetworkCard)
- [ ] 4. Split big files: WeatherMenu, WeatherScene, NetworkService, ControlMenu,
         SystemInfoMenu, MediaPage, NotificationDisplay, EnterpriseRow
- [x] 5. Per-tab lazy loading in TabView
- [ ] 6. Optional: widgets/windows/ for the four top-level widgets, prune unused colour keys
- [ ] 7. KeybindsService stays (work in progress)
- [ ] 8. Change wallpaper menu to serpentinum-like (it's very cool)
- [x] 9. Make MainPill size consistent vertically between modes.
- [ ] 10. Try to make workspace indicators when more than 5 not clip too much.
- [ ] 11. Fix slidebar widget not reaching min and max limits completely.
- [ ] 12. Improve lock screen visuals.
- [ ] 13. Add shadow to topbar without breaking the graphics (small gap appears while morphing)
- [ ] 14. Implement secondary actions on launcher (right-click/shitf+Enter) and QuickApps, like desktop files provide.
- [ ] 15. Change in system page from "Wi-Fi" to "Network", with pertinent extra changes
- [ ] 16. Allow per-monitor wallpaper selection
- [ ] 17. Fix when reverting to pill it doesn't go through expanded mode

## Flake
### Modules left to configure:
- `quickshell`
- `vscodium`
