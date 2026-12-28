# TODO
## Tasks
- [ ] 1. Change wallpaper menu to serpentinum-like (it's very cool)
- [x] 2. Fix slidebar widget not reaching min and max limits completely.
- [ ] 3. Improve lock screen visuals.
- [ ] 4. Implement secondary actions on launcher (right-click/shitf+Enter) and QuickApps, like desktop files provide.
- [ ] 5. Allow per-monitor wallpaper selection
- [x] 6. Fix when reverting to pill it doesn't go through expanded mode
- [x] 7. Establish a better naming for the shell directories
- [x] 8. Use a stardard text input across whole shell (except lock screen)
- [ ] 9. Maybe replace hyprtasking plugin with quickshell implementation
- [ ] 10. Fix nvim lsp tree bugging sometimes
- [ ] 11. Single config file (to be continued)
  - [x] User settings in config.json, editable by hand or through Config
  - [x] Bar geometry and animation durations in Style.qml
  - [ ] Text sizes, radii and spacing in Style.qml
  - [ ] Quick apps and ignored notifications (read-only under Nix)
  - [ ] Config window
- [x] 12. Add per-compositor interface to support not only hyprland
    - [x] a. Hyprland
    - [x] b. Sway (no keybind list)
    - [x] c. Niri (no keybind list)
- [x] 13. Workspace OSD indicators shake a bit when change to another workspace (end of change, only those involved)
- [ ] 14. Change topbar behavior on fullscreen (hover on top screen border to make it appear)
- [x] 15. Make system info data appear faster
- [ ] 16. Add keybind service support for sway and niri
- [ ] 17. Replace hyprshot with grim+slurp (more complex, but easier for cross-wayland compatibility)
- [x] 18. Change lip shape to more diagonal, less rectangular
- [ ] 19. Make network graph flow smoother
- [ ] 20. Unify button and entry shapes (pill vs other)

## Flake
### Modules left to configure:
- `quickshell`
- `vscodium`
