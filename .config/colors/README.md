# 🎨 Open Source Color Palettes

A curated collection of production-grade color palettes extracted and
standardized from leading open-source design systems and UI frameworks. Each
palette is structured in standard hexadecimal formats (YAML and JSON), featuring
unified semantic token mappings for light and dark themes via YAML anchors.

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

## 📁 Directory Structure

```plaintext
~/.config/colors/
├── .gitignore                          # Ignores the generated files
├── AGENTS.md                           # Design decisions and their reasons
├── palettes/                           # Palettes for interfaces
│   ├── caironoon/
│   │   └── caironoon.yaml              # Cairo Noon (draft)
│   ├── chakra/
│   │   └── chakra.yaml                 # Base colors and light/dark semantic tokens
│   ├── iris/
│   │   └── iris.yaml                   # Iris, spaced evenly for the eye (draft)
│   ├── opencolor/
│   │   ├── opencolor.arrays.json       # Array-based 10-step color scales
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

    subgraph Syntax ["Syntax Layer (*alias)"]
        Code["Text colors for code (in light and dark)"]
    end

    subgraph Consumption ["UI Consumers"]
        Themes_Output["Theme Generators / Wasm / App Styles"]
        Components["Buttons, Cards, Inputs, Modals"]
    end

    Steps -->|Referenced by Anchor| Themes
    Steps -->|Referenced by Anchor| Code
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
- **Path**: `palettes/opencolor/opencolor.yaml` &
  `opencolor.arrays.json`
- **Scale**: `0` through `9` (10 steps)
- **Hues**: `gray`, `red`, `pink`, `grape`, `violet`, `indigo`, `blue`, `cyan`,
  `teal`, `green`, `lime`, `yellow`, `orange`.
- **JSON Structure**: Array-indexed hex values for direct index lookup
  (`opencolor.arrays.json`).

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

| Palette          | Steps         | Light / Dark Scale Definition        | Semantic Tokens   | Formats    | Primary Strength                    |
| ---------------- | ------------- | ------------------------------------ | ----------------- | ---------- | ----------------------------------- |
| **Chakra UI**    | 11 (`50-950`) | Single scale + dark semantic aliases | ✅ (Light & Dark) | YAML, JSON | Modern component token ergonomics   |
| **Open Color**   | 10 (`0-9`)    | Single scale + semantic aliases      | ✅ (Light & Dark) | YAML, JSON | Compact, simple 10-step indexing    |
| **Radix Colors** | 12 (`1-12`)   | Independent light and dark scales    | ✅ (Light & Dark) | YAML, JSON | Contrast-tested functional UI roles |
| **Tailwind CSS** | 11 (`50-950`) | Single scale + semantic aliases      | ✅ (Light & Dark) | YAML, JSON | Broadest variety of hues and grays  |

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
> The JSON files hold the same colors without anchors, for environments that
> prefer standard JSON. `opencolor.arrays.json` is older and different: it has
> only the base colors, as arrays.

## 📤 Files for Other Programs

`export.sh` writes each palette in other formats, beside its YAML file.
Run it again after a change in the YAML:

```bash
# Every palette, in every format
~/.config/colors/palettes/export.sh

# Some formats of some palettes
~/.config/colors/palettes/export.sh -f css,lua iris retina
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

## 🔗 References & Original Projects

| Project            | Official Website                                                | GitHub Repository                                                       | Color Documentation / Spec                                                                                    | License |
| ------------------ | --------------------------------------------------------------- | ----------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- | ------- |
| **Chakra UI**      | [chakra-ui.com](https://chakra-ui.com/)                         | [chakra-ui/chakra-ui](https://github.com/chakra-ui/chakra-ui)           | [Chakra Theming & Colors](https://chakra-ui.com/docs/theming/colors)                                          | MIT     |
| **Open Color**     | [yeun.github.io/open-color](https://yeun.github.io/open-color/) | [yeun/open-color](https://github.com/yeun/open-color)                   | [Open Color Spec](https://yeun.github.io/open-color/)                                                         | MIT     |
| **Radix Colors**   | [radix-ui.com/colors](https://www.radix-ui.com/colors)          | [radix-ui/colors](https://github.com/radix-ui/colors)                   | [12-Step Scale Composition](https://www.radix-ui.com/colors/docs/palette-composition/understanding-the-scale) | MIT     |
| **Tailwind CSS**   | [tailwindcss.com](https://tailwindcss.com/)                     | [tailwindlabs/tailwindcss](https://github.com/tailwindlabs/tailwindcss) | [Tailwind Color Palette Reference](https://tailwindcss.com/docs/customizing-colors)                           | MIT     |
