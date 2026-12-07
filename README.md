# Launch Motion Library

An agent skill that turns a product URL into a 20-second, 1920x1080, 60 fps launch film written as Remotion code.

The agent pulls every name, number and quote from the live site, writes a viewer script and a shot plan, builds the film from tested shot recipes, and must pass automated checks before it renders.

```text
> Make a 20-second launch film for https://your-product.com about the new billing page.
```

## Before and after

Each comparison video puts several brands side by side at 60 fps for 20 seconds.

The top row shows films made without the skill. The bottom row shows films made with the skill.

### Batch 1: Community Sprints, Plata, DoorDash, Nebius

https://github.com/user-attachments/assets/9515b6ac-6841-4b2e-a606-09b6e3648b7a

[![Comparison 1 poster at 6 seconds: Community Sprints, Plata, DoorDash, Nebius](examples/posters/compare-1.jpg)](examples/compare/compare-1.mp4)

Download full resolution (3840x1108, 60 fps): [compare-1.mp4](examples/compare/compare-1.mp4)

### Batch 2: Joinee, Aesty, inDrive

https://github.com/user-attachments/assets/b633d8ee-bb5c-42d1-ab31-c3946c1187eb

[![Comparison 2 poster at 6 seconds: Joinee, Aesty, inDrive](examples/posters/compare-2.jpg)](examples/compare/compare-2.mp4)

Download full resolution (3028x1108, 60 fps): [compare-2.mp4](examples/compare/compare-2.mp4)

## All seven brands

Each poster shows frame 6 s of the film built with the skill.

| Brand | Still at 6 s (with skill) | With skill (60 fps) | Without skill (30 fps) |
| --- | --- | --- | --- |
| **Community Sprints** | <a href="examples/films-with-skill/community-sprints.mp4"><img src="examples/posters/community-sprints.jpg" alt="Community Sprints still at 6 seconds" width="320"></a> | [community-sprints.mp4](examples/films-with-skill/community-sprints.mp4) | [community-sprints.mp4](examples/films-without-skill/community-sprints.mp4) |
| **Plata** | <a href="examples/films-with-skill/plata.mp4"><img src="examples/posters/plata.jpg" alt="Plata still at 6 seconds" width="320"></a> | [plata.mp4](examples/films-with-skill/plata.mp4) | [plata.mp4](examples/films-without-skill/plata.mp4) |
| **DoorDash** | <a href="examples/films-with-skill/doordash.mp4"><img src="examples/posters/doordash.jpg" alt="DoorDash still at 6 seconds" width="320"></a> | [doordash.mp4](examples/films-with-skill/doordash.mp4) | [doordash.mp4](examples/films-without-skill/doordash.mp4) |
| **Joinee** | <a href="examples/films-with-skill/joinee.mp4"><img src="examples/posters/joinee.jpg" alt="Joinee still at 6 seconds" width="320"></a> | [joinee.mp4](examples/films-with-skill/joinee.mp4) | [joinee.mp4](examples/films-without-skill/joinee.mp4) |
| **Aesty** | <a href="examples/films-with-skill/aesty.mp4"><img src="examples/posters/aesty.jpg" alt="Aesty still at 6 seconds" width="320"></a> | [aesty.mp4](examples/films-with-skill/aesty.mp4) | [aesty.mp4](examples/films-without-skill/aesty.mp4) |
| **inDrive** | <a href="examples/films-with-skill/indrive.mp4"><img src="examples/posters/indrive.jpg" alt="inDrive still at 6 seconds" width="320"></a> | [indrive.mp4](examples/films-with-skill/indrive.mp4) | [indrive.mp4](examples/films-without-skill/indrive.mp4) |
| **Nebius** | <a href="examples/films-with-skill/nebius.mp4"><img src="examples/posters/nebius.jpg" alt="Nebius still at 6 seconds" width="320"></a> | [nebius.mp4](examples/films-with-skill/nebius.mp4) | [nebius.mp4](examples/films-without-skill/nebius.mp4) |

## Quick start

### 1. Install the skill

The skill is a plain `SKILL.md` folder, so any coding agent that reads Agent Skills can use it. It was built and tested with Claude Code and Claude Opus 5.5.

The full repository is about 220 MB because of the example films. A sparse clone downloads only the skill (about 15 MB):

```bash
git clone --depth 1 --filter=blob:none --sparse https://github.com/acooldora/launch-video-skills.git
cd launch-video-skills && git sparse-checkout set launch-motion-library
mkdir -p ~/.claude/skills && cp -R launch-motion-library ~/.claude/skills/
```

This path is for Claude Code. For one project only, copy the folder to `<project>/.claude/skills/`. For another agent, copy it to that agent's skills folder.

### 2. Install the tools

| Tool | Version | Used for |
| --- | --- | --- |
| Node.js | 18 or later | Remotion projects, icon generator, clipped-text check |
| Remotion | 4 (tested with 4.0.508) | The film itself; the agent scaffolds the project |
| ffmpeg and ffprobe | any recent | Frame review, motion checks, encoding, audio mastering |
| Python 3 | with `numpy` and `Pillow` | Automated checks and the regression suite |
| Google Chrome | any recent | Capturing the live site and the clipped-text check |
| `ELEVENLABS_API_KEY` | optional | Music bed and new sound effects; other options are in `launch-motion-library/sound/README.md` |

```bash
python3 -m pip install numpy Pillow
```

### 3. Check the install

```bash
cd ~/.claude/skills/launch-motion-library
python3 regression/run-regression.py   # expect: Regression Summary: 34/34 checks passed.
```

### 4. Ask for a film

Open your agent in an empty folder and describe the film in one message:

```text
Make a 20-second launch film for https://your-product.com.
It announces <feature>. 1920x1080, 60 fps, English. Save the MP4 to out/film.mp4.
```

The agent loads the skill on its own. You can also name it: `use the launch-motion-library skill`.

## What to expect

These numbers come from 4 test builds with Claude Opus 5.5 (`claude-opus-5-5`) in Claude Code, on 2 brands:

- **Time:** 13 to 23 minutes per film.
- **Claude usage:** USD 2.20 to 3.10 per film at API prices. Music and sound effects are billed by ElevenLabs separately.
- **Output:** `out/<name>.mp4` (H.264, BT.709, 60 fps) plus the Remotion source, `site-facts.json`, `script.md` and `shot-plan.md`, so you can edit any shot and render again.

## How it works

`launch-motion-library/SKILL.md` makes the agent work in a fixed order:

1. **Site facts.** Fetch the live site into `site-fetch/` and write every name, role, metric and quote into `site-facts.json`. Nothing on screen may come from memory.
2. **Viewer script.** Write `script.md` from `launch-motion-library/templates/script-template.md`: the viewer, their doubt, one plain caption per shot. `checks/check-script.py` validates it.
3. **Shot plan.** Pick shots from the 24 recipes in `launch-motion-library/recipes/` and write `shot-plan.md` with exact times. `checks/check-structure.py` and `checks/check-camera-budget.py` validate it.
4. **Build.** Write the Remotion film with the brand's own fonts, colours, photos and logo. Reuse the runnable components in `launch-motion-library/references/` (smooth cursor, split-logo ending, counters) instead of inventing curves.
5. **Check.** Run the automated checks below on the source and the render, then fix and render again.
6. **Review.** Cut contact sheets every 0.25 s at full size and at 390 px phone width, and score them against `launch-motion-library/rubric.md` until every line passes.
7. **Sound.** Generate an instrumental bed, place the soft effects from `launch-motion-library/sound/asmr-sfx/pack/`, and master to -14 LUFS with `launch-motion-library/sound/mix.py` and `launch-motion-library/sound/master.sh`.

## Automated checks

All checks live in `launch-motion-library/checks/`. Each one exits non-zero on failure, so the agent cannot skip it.

| Check | Fails when |
| --- | --- |
| `check-facts.py` | A name, employer, metric or chart on screen is missing from `site-facts.json` |
| `check-script.py` | `script.md` is still template text or the captions alone do not tell the story |
| `check-structure.py` | The film does not follow opening, body shots and ending |
| `check-camera-budget.py` | Too many zooms, or no variety in camera moves and transitions |
| `check-composition.py` | Frame 0 is empty, the hero is too small, or text is under 40 px (captions under 52 px) |
| `check-no-neon.py` | Source code has neon glows, halos, gradient borders or glass cards |
| `check-no-sliced-content.py` | A straight mask edge slides across a card or a line of text |
| `check-locked-plate.py` | A card moves while its counter, chart or caret is animating |
| `check-cursor.py` | The cursor teleports, moves in a straight line, or clicks without a press |
| `check-blank-gaps.py` | The stage is empty for more than 0.10 s between shots |
| `check-shake.py` | Text or UI trembles by a sub-pixel amount |
| `check-zoom-crop.py` | A zoom crops a screen shown inside a fixed window |
| `check-motion.sh` | A region trembles, a frame stutters, or nothing moves for more than 2.2 s |
| `check-icons.py` | The film imports a stock icon library or uses emoji instead of its own icon set |
| `check-encode.py` | The render is below 50 fps or below the bar films' encoding quality |
| `check-text-clip.mjs` | Text is clipped inside its box (needs `npm install` in `checks/`) |

`checks/check-rule-consistency.py` also verifies that the numbers in the docs match the numbers in the checks. `regression/run-regression.py` runs every check against known-good and known-bad samples (34 cases).

## Repository layout

| Path | Contents |
| --- | --- |
| `launch-motion-library/` | The installable skill. Start at `launch-motion-library/SKILL.md`. |
| `launch-motion-library/recipes/` | 24 phone-first shot recipes, `recipes.json`, and a Remotion studio with rendered previews |
| `launch-motion-library/references/` | 31 runnable Remotion components, listed in `launch-motion-library/REFERENCES.md` |
| `launch-motion-library/originals/` | Shot-by-shot breakdowns of real launch films: timings, easing curves, technique IDs |
| `launch-motion-library/catalogs/` | Easing curves, masks, palettes, typography, blur and shape entries |
| `launch-motion-library/checks/` | The automated checks above, with good and bad samples |
| `launch-motion-library/templates/` | Templates for `site-facts.json`, `script.md` and `shot-plan.md` |
| `launch-motion-library/sound/` | Sound effect pack, stem checks and the mastering script |
| `launch-motion-library/icons/` | Per-film SVG icon generator |
| `launch-motion-library/tools/` | Contact-sheet review and the BT.709 colour fix |
| `launch-motion-library/taste/` | `FOR-FILM.md`: visual taste rules adapted for film |
| `launch-motion-library/copy/` | `no-ai-slop` copy editor for on-screen text |
| `launch-motion-library/regression/` | Regression suite and fixed benchmark briefs |
| `launch-motion-library/models.json` | Model for each role, with the date it was last verified |
| `examples/` | Comparison videos, all 14 example films, posters, and the method for the films without the skill |

## How the example films were made

### The films with the skill

Claude Opus 5.5 (`claude-opus-5-5`) built all seven films in `examples/films-with-skill/` by following this skill.

Each film runs 20 seconds at 1920x1080 and 60 fps.

All films use English.

### The films without the skill

`examples/without-skill-method/raw_call.py` sent one isolated API request per brand to `claude-opus-5-5`.

Each request used no system prompt, no tools, adaptive thinking, high effort, and one prompt file from `examples/without-skill-method/prompts/`.

`examples/without-skill-method/render_raw.sh` rendered the returned TypeScript file in Remotion 4 at 30 fps exactly as written.

## Credits and licences

The skill is released under the [MIT License](LICENSE) by Dora Akulshina.

`launch-motion-library/taste/FOR-FILM.md` is adapted from `taste-skill` 2.5.1 by **Leonxlnx** under the MIT License.

Keep its licence file at [launch-motion-library/taste/LICENSE](launch-motion-library/taste/LICENSE).

`launch-motion-library/copy/` contains `no-ai-slop` by **Peter Yang** under the MIT License.

Keep its licence file at [launch-motion-library/copy/LICENSE](launch-motion-library/copy/LICENSE).

Brand names, logos, typefaces, and site photos in the example films belong to their respective owners.

The example films are non-commercial demonstrations of this skill.
