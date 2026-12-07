# Launch Motion Library Repository

This repository packages `launch-motion-library`, a Claude Code skill for 60 fps Remotion launch films, alongside seven comparison examples.

## What the skill does

The skill guides an agent from a live brand website to a finished 60 fps launch film in Remotion.

It provides a workflow, 24 phone-first shot recipes, motion and typography rules, measured quality thresholds, audio mastering, and automated checks.

It also bundles two MIT-licensed layers: `taste/FOR-FILM.md` (adapted from `taste-skill` 2.5.1 by Leonxlnx) and `copy/` (`no-ai-slop` by Peter Yang).

## How the example films were made

1. **Films with the skill (`examples/films-with-skill/`):** Claude Opus 5.5 (`claude-opus-5-5`) built seven films by following this skill. Each film runs 20 s at 1920x1080 and 60 fps in English.
2. **Films without the skill (`examples/films-without-skill/`):** `examples/without-skill-method/raw_call.py` sent one isolated API request per brand to `claude-opus-5-5`. Each request used no system prompt, no tools, adaptive thinking, high effort, and one prompt file from `examples/without-skill-method/prompts/`. `examples/without-skill-method/render_raw.sh` rendered each returned TypeScript file in Remotion 4 at 30 fps.

## Repository layout

- `launch-motion-library/` holds the installable Claude Code skill (copy to `~/.claude/skills/launch-motion-library/`; start at `launch-motion-library/SKILL.md`).
- `examples/compare/` holds side-by-side 60 fps comparison videos (`compare-1.mp4`, `compare-2.mp4`). Top row is without skill; bottom row is with skill.
- `examples/films-with-skill/` holds the seven 60 fps launch films (Community Sprints, Plata, DoorDash, Nebius, Joinee, Aesty, inDrive).
- `examples/films-without-skill/` holds the seven 30 fps baseline films for the same brands.
- `examples/posters/` holds the second-6 JPG stills shown in `README.md`.
- `examples/without-skill-method/` holds `raw_call.py`, `render_raw.sh`, and the seven prompt files in `prompts/`.

### Inside `launch-motion-library/`

- `SKILL.md` defines the mandatory build order and quality rules.
- `recipes/` holds 24 phone-first shot recipes with rendered previews.
- `catalogs/` holds easing curves, masks, palettes, typography, blur, shapes, and motion entries.
- `references/` holds runnable Remotion components, the split-logo ending, and the smooth cursor.
- `originals/` holds reference material.
- `checks/` holds automated checks for scripts, structure, composition, locked plates, neon bans, facts, shake, icons, and encoding.
- `taste/` and `copy/` hold the visual taste rules and on-screen copy editor.
- `templates/` holds templates for `site-facts.json`, `script.md`, and `shot-plan.md`.
- `sound/`, `icons/`, and `tools/` hold audio mastering, icon generation, and frame review helpers.
- `regression/` and `anti-slop/` hold the 34-check regression suite, benchmark briefs, and anti-slop notes.

## Verification

Run the built-in regression suite from inside `launch-motion-library/`:

```bash
cd launch-motion-library && python3 regression/run-regression.py
```

## Credits and licences

- `launch-motion-library/taste/FOR-FILM.md` is adapted from `taste-skill` 2.5.1 by Leonxlnx (MIT; see `launch-motion-library/taste/LICENSE`).
- `launch-motion-library/copy/` contains `no-ai-slop` by Peter Yang (MIT; see `launch-motion-library/copy/LICENSE`).
- Brand names, logos, and site photos in the example films belong to their owners; the films are non-commercial demonstrations.
