# Kids Bible Game

A mobile game that teaches children famous Bible stories by letting them play
through the events. Each story is its own set of levels with simple, hands-on
gameplay, and every level shares the matching Bible verse so children learn the
story while they play.

## The idea

Every well known Bible story becomes a small game:

- **David and Goliath** — the player pulls back a sling and launches stones at
  Goliath across several levels, learning how David trusted God to win a fight
  he could not win on his own.
- **Noah's Ark** — the player guides the animals safely onto the ark, two by
  two, before the flood arrives.

More stories will be added the same way: one story, a handful of short levels,
and a verse tied to each level so the lesson stays front and center.

## Built with

- **[Godot Engine 4.7](https://godotengine.org/)** — a free and open source game
  engine that can export the same project to both Android and the web.
- **GDScript** — Godot's built in scripting language.

The whole toolchain is free. The only planned cost is the one time Google Play
developer registration fee when the game is ready to publish.

## Running the project

1. Install [Godot 4.7](https://godotengine.org/download).
2. Open Godot, choose **Import**, and select the `project.godot` file in this
   folder.
3. Press **F5** (or the Play button) to run the game.

## Project layout

```
Kids-Bible-Game/
├── project.godot        Main project settings
├── icon.svg             App icon
├── scenes/              Game screens and levels
│   └── main_menu.tscn   The opening screen
├── scripts/             GDScript code
│   ├── globals/         Shared, always loaded scripts
│   └── main_menu.gd     Logic for the opening screen
├── assets/              Art, sound and fonts
└── docs/                Design notes
```

## Roadmap

- [x] Project setup and main menu
- [x] Story selection screen
- [x] Story intro screen with the Bible verse
- [x] David and Goliath: sling and stone throwing (first level)
- [ ] More David and Goliath levels
- [ ] Noah's Ark story
- [ ] Sound and music
- [ ] Web build for an online demo
- [ ] Android build for Google Play

## Playing the demo

A playable web version will be linked here once the first story is finished, so
it can be tried in a browser without installing anything.
