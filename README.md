# Bolo

Bolo is a calm, offline Android game where children aged 2 to 6 learn **Gujarati and Hindi**
through play, with English one tap away. Mithu the parrot speaks every word, so no reading is
needed. This repository holds the proof of concept (PoC) described in the *Bolo PoC PRD*.

## What is in the PoC

| Area | What it does |
| --- | --- |
| Home | Mithu (tap him to say hello), eight game tiles, a locked "4 more games · Family Pass" tile, the sticker book and a small parent button |
| Color Splash | "લાલ ફુગ્ગો દબાવો" (tap the red balloon). Level 1: 2 balloons from 4 colours; level 2: 3 from 6; level 3: 4 from 8 |
| Shape Sorter | Drag each shape to its home, or tap the shape then its home. A new board slides in until 5 shapes are placed. Levels add the triangle, then the star |
| Count the Fruits | Tap each mango or banana and Mithu counts aloud, then pick the number. Buttons show dots under each digit. Level 1: 1-3, level 2: 1-5, level 3: 1-10 |
| Word Hunt | "સૂરજ ક્યાં છે?" (where is the sun?): find the picture of the spoken word among 24 everyday words. A wrong pick says its own name, so every tap teaches a word |
| Memory Match | Turn two cards to find pairs; each card says its word as it turns. Level 1: 3 pairs, level 2: 4, level 3: 6 |
| Letter Match | Draw a line from each letter to the picture that starts with it (ક → કેરી), or tap the letter then the picture. Letters follow the chosen language. Level 1: 2 pairs a board, level 2: 3, level 3: 4 |
| Odd One Out | "કયું અલગ છે?" (which one is different?). Level 1: 3 pictures, level 2: 4, level 3: the same picture in a different colour |
| Sort the Baskets | Drag each toy into the basket of its colour, or tap the toy then the basket. Level 1: 2 baskets, 4 toys; level 2: 6 toys; level 3: 3 baskets |
| Every round | 5 tasks with progress dots, a button to hear the task again, chime and praise for a right answer, wobble and "try again" for a wrong one, a gentle hint after 8 seconds with no tap, a big play button to start, Mithu reacting throughout |
| Levels | 0 or 1 mistakes in a round moves the game up a level; 5 or more moves it down |
| Rewards | A new sticker after every round, picked at random from those not yet earned; a 24-slot sticker book; repeat stickers once all 24 are earned |
| Mithu's tree | Every finished round grows a mango on Mithu's tree; every 5 rounds unlocks a hat for Mithu (party hat, crown, flower, cap, pagdi, sunglasses), worn everywhere in the app |
| Daily gift | The first visit each day opens a gift: a bonus sticker and the word of the day. A week strip on Home shows the days played, with no streak to lose |
| Play limit | Parents choose a limit (no limit, 10, 15, 20 or 30 minutes; 20 by default). Then Mithu gets sleepy and suggests a break; a grown-up can hold to keep playing |
| Parent gate | Press and hold the lock for 3 seconds |
| Parent area | Language (Gujarati, Hindi or English), play limit and days played this week, a 7-day report of words practised with a "share with Nani and Dada" copy button, levels per game, sound switch (music and effects only, the voice stays on), Family Pass, fun-test answers, reset progress |
| Family Pass | The offer screen. No payment is taken in the PoC: the button asks the parent "Would you pay for this?" and keeps the answer on the device |

Everything works offline. There are no ads, no analytics and no network calls.

## Why children come back

Engagement is built for young children and their parents, without pressure tricks:

- **Something new every day:** the daily gift and word of the day.
- **A goal that always moves forward:** Mithu's tree and hats; stickers to collect.
- **Variety:** eight games, with levels that adapt after every round.
- **No guilt:** missing a day costs nothing; there are no lost streaks, timers or ads.
- **Parent trust:** the play limit and the weekly words report give parents a reason to keep the app.

## Voice

The app plays recorded native-speaker clips from `assets/voice/<gu|hi|en>/<clip>.mp3` when every
part of a sentence has one. Until the recordings exist it uses the phone's text-to-speech; if the
phone has no Gujarati or Hindi voice, it reads the Latin spelling (for example "laal fuggo dabaavo")
with an Indian English voice.

- All spoken words live in `lib/core/l10n/content.dart`. **Have a native Gujarati and Hindi speaker
  check that file before testing with families.**
- `docs/voice_script.md` lists every line to record. Regenerate it with `python3 tool/voice_script.py`.

## Run it

Requires Flutter 3.47.7 (stable) and an Android device or emulator.

```bash
flutter pub get
flutter run
```

```bash
flutter test
```

```bash
flutter build apk --release
```

The GitHub Actions workflow in `.github/workflows/flutter.yml` checks formatting, runs the analyzer
and tests, and builds a release APK on every push (download it from the run's artifacts).

## Project structure

```
lib/
  main.dart, app.dart
  core/
    audio/        sound effects, voice (recorded clips, then text-to-speech)
    l10n/         languages and every spoken word
    painters/     Mithu, balloons, shapes, fruits (drawn in code, no image files)
    storage/      on-device key-value store (Hive)
    theme/        Calm playroom colours and type
    widgets/      squishy buttons, Mithu, the shared round frame
  features/
    home/  daily/ (gift, tree, break, play timer)  progress/  settings/  stickers/  parent/
  games/
    mini_game.dart        shared game definition
    round_controller.dart the 5-task round loop, hints and Mithu's mood
    game_registry.dart    list of games
    color_splash/  shape_sorter/  count_fruits/  word_hunt/  memory_match/
    letter_match/  odd_one_out/  sort_baskets/      logic + screen per game
assets/
  fonts/    Nunito, Baloo Bhai 2 (Gujarati), Baloo 2 (Hindi), with their OFL licences
  sounds/   synthesised effects (regenerate: python3 tool/make_sounds.py)
  voice/    recorded clips go here
```

**Adding a game** = a new folder under `lib/games/` with its logic and screen, plus one entry in
`lib/games/game_registry.dart`.

## Fun test checklist

1. Pick the language in the parent area (hold the lock for 3 seconds).
2. Hand the phone to the child on the home screen and give no instructions.
3. Watch for 10 minutes: where they get stuck, what makes them smile.
4. At the end, open the Family Pass with the parent and tap the button: their answer is counted
   under "Fun test: would parents pay?" in the parent area.
