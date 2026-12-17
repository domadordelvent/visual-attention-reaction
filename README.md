# Visual Attention & Reaction

**v1.0.0 · Godot 4.7.2 · GDScript · MIT**

Respond to target shapes and colors in four blocks of ten stimuli. The progress bar separates blocks while the central field stays clear.

| Start screen | Exercise |
| --- | --- |
| ![Visual Attention & Reaction start screen](screenshots/cover.png) | ![Visual Attention & Reaction exercise](screenshots/exercise.png) |

This exercise is part of a modular cognitive training platform. It runs independently and integrates with [Cognitive Games for Odoo 18](https://github.com/domadordelvent/odoo-cognitive-games). It is not a clinical diagnostic instrument. No claim of clinical efficacy is made.

## Quick start

Import `project.godot` in Godot 4.7.2 and press **F5**. For a fresh checkout from a terminal, run the following commands in the repository root.

```sh
godot --headless --editor --import
godot --path .
```

## Odoo integration

Open **Cognitive Games → Play** in [18.0.8.0.0](https://github.com/domadordelvent/odoo-cognitive-games/releases/tag/18.0.8.0.0). The bundled Web export queues completed sessions for the signed-in user. **Results** retains the original JSON and **Statistics** supports longitudinal review. Retries reuse the session ID to prevent duplicates.

![Visual Attention & Reaction running in Odoo](screenshots/odoo.png)

Desktop sessions are written to `user://cognitive-results/visual-attention-reaction/`. Set `COGNITIVE_RESULTS_DIR` to change the parent directory.

## Features

- Normal and Advanced modes with new targets in each block.
- Forty stimuli per session, arranged in four blocks of ten.
- Five programmatically drawn shapes and four colors, with large, responsive figures.
- Randomized stimulus order and intervals, including distractors sharing target features.
- Reaction times in milliseconds, accuracy, response outcomes, and local session history.
- Configurable presentation duration and interval bounds.
- Interface sounds and Mute/Unmute, with silent stimulus presentation and responses.
- Offline operation without accounts, analytics, network services, or external runtime dependencies.

## Modes

| Mode | Target definitions per block | Respond when… |
| --- | --- | --- |
| **Normal** | One shape-and-color combination | The displayed figure matches both the target shape and its color. |
| **Advanced** | Two distinct shape-and-color combinations | The displayed figure matches either complete target combination. |

Each block has three target presentations and seven distractors: **30% targets** over the session. In Advanced mode, both definitions appear in every block, split two appearances to one; which definition gets the extra appearance is randomized. Distractors can share a target’s shape with a different color, or its color with a different shape.

Targets change between blocks. A combination from the immediately preceding block is not reused as a new target, although an old target may subsequently appear as a distractor.

## How to play

1. Select **Normal Mode** or **Advanced Mode** on the initial screen.
2. Choose the presentation duration and the minimum/maximum blank intervals, or keep the defaults: **1 second visible**, with randomized **1–4 second intervals**.
3. Select **Start Game** and memorize the target preview shown for **3 seconds**.
4. After the **3–2–1** countdown, click anywhere in the application window when a target appears. A left mouse press or touchscreen press counts; clicking directly on the figure is unnecessary.
5. Ignore distractors. Only the first response during each stimulus counts, and the figure remains visible for its full configured duration.
6. After every ten stimuli, a **NEW TARGET** or **NEW TARGETS** announcement appears for **1.5 seconds**, followed by the next preview and countdown. The session continues automatically.
7. Review the results, repeat the test, or open **Session history**.

Preview, transition, countdown and interface-control clicks do not count. Clicking during a blank interval is a premature response. **End test** or losing application focus ends the incomplete session without saving it. Mute/Unmute remains available during the test and does not count as a response.

Presentation duration can be set from 0.5 to 5 seconds; interval bounds can be set from 0.25 to 10 seconds. The minimum interval must not exceed the maximum. There are no sounds or immediate success/error indicators during individual stimuli or responses.

## Measurements and results

| Measurement | Meaning |
| --- | --- |
| **Hits** | Target stimuli receiving a valid response. |
| **Omissions** | Target stimuli disappearing without a valid response. |
| **False alarms** | Responses to distractor stimuli. |
| **Correct rejections** | Distractors correctly left unanswered. |
| **Premature responses** | Clicks during blank intervals, counted separately. |
| **Mean / median reaction time** | Summary of valid target-response times. |
| **Fastest / slowest reaction time** | Minimum and maximum valid target-response times. |
| **Accuracy** | `(hits + correct rejections) / total stimuli × 100`. |

Reaction windows begin after Godot’s completed-render signal. Response timestamps use the monotonic microsecond clock and are converted to milliseconds; the interface displays one decimal place. Duplicate presses cannot replace the first reaction time. A response at or after the stimulus deadline cannot rescue an omission. Reaction-time summaries use **hits only**; missing values display an em dash.

Lower reaction times are useful only alongside accuracy. Compare sessions using the **same mode and timing settings**. These are software measurements: display refresh, GPU presentation, input hardware and operating-system scheduling introduce uncalibrated physical latency.

## Local session history and privacy

The latest **ten completed sessions in total** are saved on the device, newest first, with dates, mode, timing settings and statistics. History has separate **Normal** and **Advanced** views; unsupported older records are not relabelled. Loading or filtering history does not rewrite existing results.

Godot stores this application’s history at `user://sessions.json`. On a standard Ubuntu installation this resolves to:

```text
~/.local/share/godot/app_userdata/Visual Attention & Reaction/sessions.json
```

The location follows Godot’s platform conventions and `XDG_DATA_HOME` where applicable. Incomplete sessions are not saved. Save errors appear in the interface. Session history is not included in this repository or uploaded by the application.

## Requirements and installation

- **Godot 4.7.2 Standard**; the .NET edition is not required.
- A desktop environment supporting Godot’s Compatibility renderer.
- For audible Linux playback, a working audio output such as PulseAudio or PipeWire’s PulseAudio-compatible service.

Clone the project:

```sh
git clone https://github.com/domadordelvent/visual-attention-reaction.git
cd visual-attention-reaction
```

In the Godot Project Manager, choose **Import**, select `project.godot`, open the project, and press **F5**. Alternatively, if Godot is on your PATH:

```sh
godot --path .
```

The default window is 800×900 and can be resized down to 360×480. Menu, results and history screens scroll when needed. This is a standalone project; sibling cognitive games are not required.

## Automated verification

Run from the repository root with Godot 4.7.2 on PATH:

```sh
# Scheduling, both mode flows, precise response timing, statistics and history.
godot --headless --path . --script tests/run.gd

# Real rendering, mouse input, mode/history controls, shapes and resizing.
godot --path . --audio-driver Dummy --script tests/preview.gd

# Linux audio mixing, mute/unmute and silent stimuli/responses in both modes.
godot --display-driver headless --audio-driver PulseAudio --path . --script tests/audio.gd
```

The rendered suite requires a graphical display and should run sequentially with other GUI tests because changing focus ends an active test. It covers both complete four-block modes and windows at **360×480, 800×900 and 1280×720**. The audio suite uses the real system mixer and captures only the application’s UI audio bus. It does not record a microphone or modify system volume. Automated sessions write isolated temporary history files under `/tmp`, not personal session history.

## License

The game is released under the [MIT License](LICENSE). DejaVu Sans retains its [font license](presentation/LICENSE.txt). See the [Godot license and third-party notices](https://godotengine.org/license/).
