# 🎨 Open Source Color Palettes

A curated collection of color palettes: some from leading open-source design
systems and UI frameworks, and some of our own. Each palette is one YAML file
with hexadecimal colors, and the same semantic tokens for light and dark themes.

The YAML files are the only source. Scripts generate every other format from
them, such as CSS, JSON, and Lua: see
[Files for Other Programs](#-files-for-other-programs).

## 🚀 Overview

Design systems establish predictable, accessible visual hierarchies using
numerical color scales and semantic aliases. This repository organizes color
definitions from:

- **[Chakra UI](https://chakra-ui.com/)** – Balanced scales with semantic
  component states and neutral dark bases.
- **[Open Color](https://yeun.github.io/open-color/)** – Clean, vibrant 10-step
  UI color scales optimized for standard interfaces.
- **[Radix Colors](https://www.radix-ui.com/colors)** – Accessible 12-step
  scales tailored for specific UI roles (backgrounds, borders, solids, text)
  across light and dark modes.
- **[Tailwind CSS](https://tailwindcss.com/)** – Extensive 11-step scales
  covering multiple gray families and rich accent hues.

It also has colors of our own: the palettes **Iris**, **Retina**, and **Cairo
Noon**, and **Pupil**, a color scheme for terminals. The reasons behind them are
in [Palette Decisions](#-palette-decisions) and
[Terminal color schemes](#terminal-color-schemes).

## 📁 Directory Structure

```plaintext
~/.config/colors/
├── .gitignore                          # Ignores the generated files
├── AGENTS.md                           # Rules for AI agents
├── palettes/                           # Palettes for interfaces
│   ├── caironoon/
│   │   └── caironoon.yaml              # Cairo Noon (draft)
│   ├── chakra/
│   │   └── chakra.yaml                 # Base colors and light/dark semantic tokens
│   ├── iris/
│   │   └── iris.yaml                   # Iris, spaced evenly for the eye (draft)
│   ├── opencolor/
│   │   └── opencolor.yaml              # Keyed swatches and semantic token mappings
│   ├── radix/
│   │   └── radix.yaml                  # 12-step functional light/dark scales & semantic tokens
│   ├── retina/
│   │   └── retina.yaml                 # Retina, hues that look like their names (draft)
│   ├── tailwind/
│   │   └── tailwind.yaml               # 50–950 color steps and light/dark semantic tokens
│   ├── build-page.sh                   # Builds the colors that the page shows
│   ├── convert.sh                      # Converts one palette to another format
│   ├── export.sh                       # Writes palettes as files for other programs
│   └── palettes.html                   # Compares the palettes
└── terminal/                           # 16-color terminal schemes
    ├── pupil/
    │   └── pupil.yaml                  # Six colors, regular and bright (draft)
    ├── build-terminal.sh               # Builds the colors that the page shows
    ├── export-terminal.sh              # Writes theme files for terminals
    └── terminal.html                   # Previews the color schemes
```

## 🏗️ Token Architecture

All YAML definitions follow a two-tier token hierarchy powered by native **YAML
anchors (`&`)** and **aliases (`*`)**. Changing a base color definition
automatically updates all dependent semantic tokens without duplication.

```mermaid
flowchart TD
    subgraph Base ["Base Layer (&anchor)"]
        RawHex["Raw Hex Values<br/>(#ffffff, #0f172a, ...)"]
        Steps["Numerical Scales<br/>(50-950 / 0-9 / 1-12)"]
        RawHex --> Steps
    end

    subgraph Semantic ["Semantic Layer (*alias)"]
        Themes["Semantic colors (in light and dark)"]
        BG["bg (primary, subtle, muted, panel, ...)"]
        FG["fg (primary, muted, subtle, inverted, ...)"]
        Border["border (primary, subtle, error, ...)"]
        Accents["accents (solid, focusRing, contrast, ...)"]

        Themes --> BG
        Themes --> FG
        Themes --> Border
        Themes --> Accents
    end

    subgraph Syntax ["Syntax Layer (semantic path)"]
        Code["Text colors for code (in light and dark)"]
    end

    subgraph Consumption ["UI Consumers"]
        Themes_Output["Theme Generators / Wasm / App Styles"]
        Components["Buttons, Cards, Inputs, Modals"]
    end

    Steps -->|Referenced by Anchor| Themes
    Themes -->|Referenced by Path| Code
    Semantic --> Consumption
    Syntax --> Consumption
```

### File Layout

Each palette file has the base colors, two modes with colors for interfaces, and
one set of colors for code:

```yaml
colors: # base scales
light:
  semantic: # bg, fg, border, gray, and one group per hue
dark:
  semantic:
accent: cyan # semantic color that is also the accent
syntax: # text colors for code, as references to semantic
```

The accent is written once, by name. `convert.sh` and `export.sh` copy that
color to `accent` in each mode: `accent.solid`, `accent.fg`, and so on.

| Palette    | Accent   |
| ---------- | -------- |
| Cairo Noon | `teal`   |
| Chakra     | `teal`   |
| Iris       | `cyan`   |
| Open Color | `teal`   |
| Radix      | `teal`   |
| Retina     | `teal`   |
| Tailwind   | `teal`   |

### Unified Semantic Token Keys

Each palette standardizes on the following core semantic tokens:

| Token Group | Keys                                                                                                           | Purpose                                                    |
| ----------- | -------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- |
| `bg`        | `primary`, `subtle`, `muted`, `emphasized`, `inverted`, `panel`, `error`, `warning`, `success`, `info`, `hint` | Background fills, surfaces, cards, and notification panels |
| `fg`        | `primary`, `muted`, `subtle`, `inverted`, `error`, `warning`, `success`, `info`, `hint`                        | Text, icons, and foreground indicators                     |
| `border`    | `primary`, `muted`, `subtle`, `emphasized`, `inverted`, `error`, `warning`, `success`, `info`, `hint`          | Element outlines, dividers, and card borders               |
| `[hue]`     | `contrast`, `fg`, `subtle`, `muted`, `emphasized`, `solid`, `focusRing`, `border`                              | Component-level token suites for interactive accents       |

### Syntax Token Keys

Every palette has the same `syntax` keys. Each one is a reference to a semantic
color, so a change there reaches the code too. The same reference gives the
light color in light mode and the dark color in dark mode:

```yaml
syntax:
  keyword: semantic.violet.fg
```

YAML has no alias of an alias, so these are plain paths: a YAML parser returns
them as text. `convert.sh` replaces them with colors, or with `var()` in
CSS. Its output has `light.syntax` and `dark.syntax`, each with its own colors.

| Keys                               | Color          |
| ---------------------------------- | -------------- |
| `keyword`                          | violet, purple |
| `function`, `tag`                  | blue           |
| `type`                             | cyan           |
| `string`, `inserted`               | green, emerald |
| `parameter`, `attribute`, `escape` | orange         |
| `regexp`                           | orange         |
| `number`, `constant`               | pink           |
| `deleted`, `invalid`               | red            |
| `variable`, `property`             | `fg.primary`   |
| `operator`, `punctuation`          | `fg.muted`     |
| `comment`                          | `fg.subtle`    |

Hues use their `fg` color. `comment` uses `fg.subtle`, or `fg.muted` where the
subtle gray has less than 4.5:1 on the background. In light mode, two palettes
have text colors below 4.5:1: Radix (4.3:1) and Open Color (4.1:1).

## 🎨 Included Palettes

### ⚡ Chakra UI

- **Original Project**: [Website](https://chakra-ui.com/) ·
  [GitHub](https://github.com/chakra-ui/chakra-ui) ·
  [Color Tokens Guide](https://chakra-ui.com/docs/theming/colors)
- **Path**: `palettes/chakra/chakra.yaml`
- **Scale**: `50`, `100`, `200`, `300`, `400`, `500`, `600`, `700`, `800`,
  `900`, `950`
- **Neutral Base**: Black is configured as `#09090b` (zinc-tinted dark base).
- **Hues**: `gray`, `red`, `orange`, `yellow`, `green`, `teal`, `blue`, `cyan`,
  `purple`, `pink`.

### 🌈 Open Color

- **Original Project**: [Website](https://yeun.github.io/open-color/) ·
  [GitHub](https://github.com/yeun/open-color) ·
  [Color Specification](https://yeun.github.io/open-color/)
- **Path**: `palettes/opencolor/opencolor.yaml`
- **Scale**: `0` through `9` (10 steps)
- **Hues**: `gray`, `red`, `pink`, `grape`, `violet`, `indigo`, `blue`, `cyan`,
  `teal`, `green`, `lime`, `yellow`, `orange`.

### 📐 Radix Colors

- **Original Project**: [Website & Playground](https://www.radix-ui.com/colors)
  · [GitHub](https://github.com/radix-ui/colors) ·
  [12-Step Scale Guide](https://www.radix-ui.com/colors/docs/palette-composition/understanding-the-scale)
- **Path**: `palettes/radix/radix.yaml`
- **Scale**: `1` through `12` (12-step functional scale)
- **Roles per Step**:
  - `1–2`: App and page backgrounds (subtle canvas)
  - `3–5`: Component backgrounds (interactive / hover / active)
  - `6–8`: Borders and subtle accents
  - `9–10`: Solid brand / primary action backgrounds
  - `11–12`: Accessible foreground text (low-contrast secondary & high-contrast
    primary)
- **Hues**: 30+ light and dark color scales including `slate`, `mauve`, `olive`,
  `sage`, `sand`, `bronze`, `gold`, `iris`, `ruby`, `jade`, `mint`, `sky`,
  `amber`, `tomato`, and more.

### 🌊 Tailwind CSS

- **Original Project**: [Website](https://tailwindcss.com/) ·
  [GitHub](https://github.com/tailwindlabs/tailwindcss) ·
  [Default Colors Reference](https://tailwindcss.com/docs/customizing-colors)
- **Path**: `palettes/tailwind/tailwind.yaml`
- **Scale**: `50`, `100`, `200`, `300`, `400`, `500`, `600`, `700`, `800`,
  `900`, `950`
- **Gray Variations**: 5 dedicated gray families (`slate`, `gray`, `zinc`,
  `neutral`, `stone`).
- **Accent Hues**: `red`, `orange`, `amber`, `yellow`, `lime`, `green`,
  `emerald`, `teal`, `cyan`, `sky`, `blue`, `indigo`, `violet`, `purple`,
  `fuchsia`, `pink`, `rose`.

## 📊 Comparison Matrix

| Palette          | Steps         | Light / Dark Scale Definition        | Semantic Tokens   | Primary Strength                    |
| ---------------- | ------------- | ------------------------------------ | ----------------- | ----------------------------------- |
| **Chakra UI**    | 11 (`50-950`) | Single scale + dark semantic aliases | ✅ (Light & Dark) | Modern component token ergonomics   |
| **Open Color**   | 10 (`0-9`)    | Single scale + semantic aliases      | ✅ (Light & Dark) | Compact, simple 10-step indexing    |
| **Radix Colors** | 12 (`1-12`)   | Independent light and dark scales    | ✅ (Light & Dark) | Contrast-tested functional UI roles |
| **Tailwind CSS** | 11 (`50-950`) | Single scale + semantic aliases      | ✅ (Light & Dark) | Broadest variety of hues and grays  |

## 🛠️ Usage & Integration

### CLI / Shell with `yq`

Query base colors or resolved semantic tokens directly from the terminal:

```bash
# Query Tailwind slate-500
yq '.colors.slate.500' ~/.config/colors/palettes/tailwind/tailwind.yaml

# Query Radix light primary background
yq '.light.semantic.bg.primary' ~/.config/colors/palettes/radix/radix.yaml

# Query Chakra dark mode surface panel
yq '.dark.semantic.bg.panel' ~/.config/colors/palettes/chakra/chakra.yaml
```

### Python (`PyYAML`)

```python
import yaml
from pathlib import Path

config_path = Path.home() / ".config/colors/palettes/tailwind/tailwind.yaml"

with open(config_path, "r", encoding="utf-8") as f:
    # PyYAML automatically resolves anchors and aliases
    palette = yaml.safe_load(f)

# Access base swatch
print("Slate 500:", palette["colors"]["slate"][500])

# Access semantic token
print("Dark primary background:", palette["dark"]["semantic"]["bg"]["primary"])
```

### Node.js (`yaml`)

```javascript
import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import YAML from "yaml";

const file = readFileSync(
  join(homedir(), ".config/colors/palettes/radix/radix.yaml"),
  "utf8",
);

// Parsed document automatically resolves anchor references
const tokens = YAML.parse(file);

console.log("Light BG Panel:", tokens.light.semantic.bg.panel);
console.log("Dark Solid Blue:", tokens.dark.semantic.blue.solid);
```

> [!TIP]
> When parsing the YAML files, ensure your YAML loader resolves anchors and
> aliases (such as `safe_load` in Python or `YAML.parse` in JS/TS) so semantic
> tokens resolve directly to their hexadecimal strings.

> [!NOTE]
> If your program cannot read YAML anchors, use a generated file instead, such
> as the JSON from `export.sh`.

## 📤 Files for Other Programs

`export.sh` writes each palette in other formats, beside its YAML file or in a
directory of your choice. Run it again after a change in the YAML:

```bash
# Every palette, in every format
~/.config/colors/palettes/export.sh

# Some formats of some palettes
~/.config/colors/palettes/export.sh -f css,lua iris retina

# In another directory: ./theme/iris/iris.css
~/.config/colors/palettes/export.sh -f css -o theme iris
```

| Format      | File             | Example                            |
| ----------- | ---------------- | ---------------------------------- |
| `css`       | `iris.css`       | `var(--syntax-keyword)`            |
| `flat.yaml` | `iris.flat.yaml` | `light.syntax.keyword: "#6d4787"`  |
| `go`        | `iris.go`        | `iris.LightSyntaxKeyword`          |
| `h`         | `iris.h`         | `IRIS_LIGHT_SYNTAX_KEYWORD`        |
| `js`        | `iris.js`        | `light.syntax.keyword`             |
| `json`      | `iris.json`      | `.light.syntax.keyword`            |
| `lua`       | `iris.lua`       | `iris.light.syntax.keyword`        |
| `py`        | `iris.py`        | `iris.light["syntax"]["keyword"]`  |
| `rs`        | `iris.rs`        | `iris::LIGHT_SYNTAX_KEYWORD`       |
| `toml`      | `iris.toml`      | `keyword` in `[light.syntax]`      |
| `ts`        | `iris.ts`        | `light.syntax.keyword`, with types |

Git ignores these files, through `.gitignore`. After a fresh clone, run
`export.sh` for them, and `build-page.sh` for the colors of the page.

Every file has the accent of its palette. To use another semantic color, add
`-a`:

```bash
~/.config/colors/palettes/export.sh -a blue iris
```

`convert.sh` prints one palette in one format, or writes it to a file of your
choice. It takes a name or any YAML file:

```bash
~/.config/colors/palettes/convert.sh -f css -o theme.css iris
```

All scripts work from any directory, and through symbolic links.

## 🧭 Palette Decisions

### Reference palettes keep their original colors

Chakra, Open Color, Radix, and Tailwind are there to compare with, so their
`colors` must stay exactly like the originals. Only `semantic` and `syntax` are
ours. In Open Color, the light text colors use darker steps than before, because
code was too pale.

### Iris has eight hues at equal distances

It is made for the human eye. The hues are as far apart as possible, start from
red, and are named after what they look like. More hues were tried, up to 16,
but neighbors became too similar.

At the same step, every family has the same luminance, so a step gives the same
contrast in every color. Yellow looks olive at that luminance, so Iris has no
yellow.

### Retina has fourteen hues that look like their names

Equal distances pull hues away from their names, so Retina does not have them.
Its yellow is lighter than the other hues, with dark text on its solid color,
because a darker yellow is not yellow. Red and the grays are the same as in
Iris.

### Code colors are references

`syntax` is written once, and each color points to a semantic color, such as
`semantic.blue.fg`. The same path gives the right color in light and dark mode,
and a change in `semantic` reaches the code too.

`comment` uses `fg.subtle`, or `fg.muted` in the palettes where the subtle gray
is hard to read.

### Every palette has an accent

`accent` names one of the semantic colors. The defaults are in the table under
[File Layout](#file-layout).

White text on a solid teal has less than 4.5:1 in the four reference palettes,
and only 2.6:1 in Open Color. The owner knows this and chose to keep it.

### Changing a palette

1. Edit the YAML file of the palette. Keep the same keys in all palettes: the
   page and the scripts expect them.
2. Look at the result in `palettes.html`. This command updates the page after
   every change:

   ```bash
   ./palettes/build-page.sh -w
   ```

3. Write the files for other programs again:

   ```bash
   ./palettes/export.sh
   ```

4. Update this file and the comment at the top of the YAML file, if a decision
   changed. A new palette also goes in the list in `build-page.sh`.

## Terminal Color Schemes

**Pupil** is the only scheme. It has six colors (red, green, yellow, blue,
magenta, and cyan), black, and white, each regular and bright. It comes in light
and dark mode, with five gray temperatures: cold, cool, neutral, warm, and hot.

### Goals

1. Colors are easy to tell apart, as the human eye sees them.
2. Text is comfortable to read for a long time.
3. The result looks good. The owner judges this by eye in a real terminal, and
   that judgment wins over a better number.

### Decisions

#### Distances are measured in OKLab

OKLab is built so that equal distances look about equally different. Distances
in RGB or HSL do not match what the eye sees. Contrast is measured separately,
with the WCAG formula, because it answers another question: whether text is
readable on its background.

#### The six colors are as far apart as possible

A terminal has only six colors, so each one must be easy to recognize. Their
luminance differs on purpose. Making it equal would remove one of the ways to
tell them apart.

#### Saturation is limited in dark mode

Dark colors stay at or below an OKLCH chroma of 0.15. Stronger colors would be
further apart, but they are tiring to read on a dark background. Light mode does
not have this limit, and reaches 0.20.

#### Bright means more contrast

Bright colors are lighter in dark mode and darker in light mode. Many terminals
draw bold text in bright colors, so bold text must never become harder to read.
In dark mode, the gap between regular and bright was widened because the two
looked too similar.

#### Light red and green are lighter than the maximum distance needs

The largest possible distance made light red and green almost black. They were
made lighter so that they still look red and green.

#### Light yellow has less contrast than the rest

Its contrast is 4.3:1, below the 4.5:1 of the other colors. A darker yellow
turns brown or olive, and the owner does not want olive.

#### Black is near the background, and white is near the text

In light mode, black is therefore light and white is dark. Programs that use
black for a bar and white for its text then stay readable in both modes.

#### The dark background is darker than the darkest Iris gray

The grays come from [Iris](palettes/iris/iris.yaml), so that terminals match
interfaces. Two dark mode grays were added for Pupil only:

- **975**, the background. Iris 950 looked too light in the terminal. A darker
  background also gives every color more contrast.
- **925**, black. It was chosen by eye, after trying lighter and darker steps
  between 800 and 900.

Black is a compromise between two needs. A darker black makes black text on a
colored background easier to read, but brings black closer to the background:

| Neutral black | Against the background | Black text on colors |
| ------------- | ---------------------- | -------------------- |
| 900 `#313131` | 1.31:1                 | at least 4.6:1       |
| 925 `#292929` | 1.17:1                 | at least 5.1:1       |

> [!WARNING]
> Do not make black darker than 925. It would almost disappear, and bars and
> menus that use it as a background would lose their edges.

Regular black is not meant for text on the normal background. Bright black is
the gray for comments and hints.

#### The selection stays at gray 900 in dark mode

It is lighter than black, so selected text is still easy to see. Colored text on
it keeps a contrast of at least 4.5:1.

#### Temperatures change only the grays

The six colors are the same in all five temperatures. A red must mean the same
thing when only the temperature changes. Each gray step has about the same
contrast in every temperature.

### Current values

Measured on 2026-12-26 from `pupil.yaml`. Contrast is the lowest value in the
five temperatures. Distance is between neighbors on the color wheel.

| Measure                         | Dark        | Light                     |
| ------------------------------- | ----------- | ------------------------- |
| Distance, regular colors        | 0.173–0.175 | 0.195–0.207               |
| Distance, bright colors         | 0.138–0.151 | 0.157–0.213               |
| Distance, regular to bright     | 0.124–0.152 | 0.091–0.118               |
| Contrast, normal text           | 12.7:1      | 12.1:1                    |
| Contrast, regular colors        | 6.0:1       | 4.6:1, except yellow, 4.3 |
| Contrast, bright colors         | 9.7:1       | 7.0:1                     |
| Contrast, comments              | 4.9:1       | 4.9:1                     |
| Contrast, comments on selection | 3.7:1       | 3.9:1                     |
| Contrast, colors on selection   | 4.5:1       | 3.4:1                     |
| Contrast, black text on colors  | 5.1:1       | 3.4:1                     |

Known weak points are comments on the selection in both modes, and colors on the
selection in light mode.

### Tried and rejected

- **Twelve hues of equal clarity.** In this scheme, called Retina, each bright
  color was the next hue: bright red was orange, for example. Colors looked
  mixed up, and bold text changed hue in terminals that draw bold as bright. It
  was removed. The Retina palette for interfaces is something else.
- **Colors chosen for color blindness.** This made dark cyan too dark. The owner
  does not need it, so cyan is light again.
- **Olive yellows** in light mode, and a **cyan close to black**.

### Exported themes

`export-terminal.sh` writes to `~/.config` for foot, Alacritty, Ghostty, st, and
xterm.

- Themes are named `pupil-<temperature>_<light or dark>`, for example
  `pupil-cool_dark`. The mode comes last, so that the `mode` script can switch
  an Alacritty theme by replacing that word. A foot file holds both modes, so
  its name has no mode.
- The script replaces only files that it wrote before, which it recognizes from
  their first line.
- It never activates a theme. The owner chooses the theme in each terminal's
  settings, so do not change those settings without being asked.

> [!TIP]
> If the colors look wrong in Alacritty, first check the theme name in
> `alacritty.toml`. When the file does not exist, Alacritty uses its own colors
> and does not make the problem obvious.

### Changing a color

1. Edit `terminal/pupil/pupil.yaml`. Change a color in `colors`, or point a role
   in `semantic` to another step. Apply a gray change to all five temperatures.
2. Check the contrast and distance against the table above.
3. Rebuild the page data and the themes:

   ```bash
   ./terminal/build-terminal.sh
   ./terminal/export-terminal.sh
   ```

4. Look at the result in `terminal.html`, and in a terminal that uses Pupil.
5. Update this file, and the comment at the top of `pupil.yaml`, if a decision
   or a number changed.

## 🔗 References & Original Projects

| Project            | Official Website                                                | GitHub Repository                                                       | Color Documentation / Spec                                                                                    | License |
| ------------------ | --------------------------------------------------------------- | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- | ------- |
| **Chakra UI**      | [chakra-ui.com](https://chakra-ui.com/)                         | [chakra-ui/chakra-ui](https://github.com/chakra-ui/chakra-ui)           | [Chakra Theming & Colors](https://chakra-ui.com/docs/theming/colors)                                          | MIT     |
| **Open Color**     | [yeun.github.io/open-color](https://yeun.github.io/open-color/) | [yeun/open-color](https://github.com/yeun/open-color)                   | [Open Color Spec](https://yeun.github.io/open-color/)                                                         | MIT     |
| **Radix Colors**   | [radix-ui.com/colors](https://www.radix-ui.com/colors)          | [radix-ui/colors](https://github.com/radix-ui/colors)                   | [12-Step Scale Composition](https://www.radix-ui.com/colors/docs/palette-composition/understanding-the-scale) | MIT     |
| **Tailwind CSS**   | [tailwindcss.com](https://tailwindcss.com/)                     | [tailwindlabs/tailwindcss](https://github.com/tailwindlabs/tailwindcss) | [Tailwind Color Palette Reference](https://tailwindcss.com/docs/customizing-colors)                           | MIT     |
