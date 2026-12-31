# ui/

Reserved for reusable UI scenes and widgets added in later stages (stage 8):

- inventory and crafting screens, quest journal, map, save slots, key-rebinding screen,
  touch controls overlay.

Stage 0 builds its menus and HUD from scripts in `scripts/ui/`:

| Script | Role |
| --- | --- |
| `ui_theme.gd` | Shared colours, fonts (Kenney, CC0), button and panel styles |
| `main_menu.gd` | Title screen UI over the live world preview |
| `settings_panel.gd` | Audio, sensitivity, invert Y and fullscreen options |
| `how_to_play_panel.gd` | Story hook, task and control scheme |
| `hud.gd` | Quest card, beacon counter, clock, prompt, toast, pause wiring |
| `pause_menu.gd` | Pause overlay with Resume, Settings, Return to menu, Quit |
