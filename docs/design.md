# Design notes

This document collects the plan for the game so the direction stays clear as it
grows. It is a working document and will change as ideas are tried out.

## Goal

Teach children famous Bible stories by letting them play through the events.
Learning happens through play: the child does the thing the story is about, and a
short verse ties the level back to Scripture.

## Structure

The game is built out of **stories**. Each story is a themed set of short
**levels**. Every level:

- has a small, clear goal a child can understand,
- shows the matching Bible verse,
- adds one sentence of story progression so the whole tale is told across the
  levels.

### Screen flow

```
Main Menu  ->  Story Select  ->  Story Intro  ->  Level  ->  Level Complete
                                     ^                            |
                                     +-------- next level --------+
```

## First story: David and Goliath

A slingshot game in the spirit of Angry Birds.

- The player drags back a sling and releases to throw a stone.
- Goliath stands across the screen; hitting him the right way wins the level.
- Later levels add small twists (distance, obstacles, moving target).
- Verses and narration explain that David won because he trusted God, not
  because he was the strongest.

## Second story: Noah's Ark

A gentle sorting and guiding game.

- Animals appear and must reach the ark before the flood rises.
- Animals come in pairs, matching "two of every kind."
- Verses and narration explain obedience and God's promise.

## Art and sound

All assets will be free to use and free of licensing cost. Good sources:

- [Kenney](https://kenney.nl/) — public domain game art and audio.
- [OpenGameArt](https://opengameart.org/) — community assets (check each licence).

Licences for anything used will be recorded so the project stays clean and
shareable.

## Deployment

Godot can export the same project two ways:

- **Web (HTML5)** — hosted for free on GitHub Pages or itch.io so anyone,
  including recruiters, can play a demo from a link with no install.
- **Android** — packaged as an app and published on Google Play (one time
  developer fee).

## Principles

- Keep each level short and readable for a young child.
- Keep the Bible text accurate and let it lead the lesson.
- Keep the code and assets free and open so the project is easy to share.
