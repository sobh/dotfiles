# 🎨 Colors

Read this before changing anything in this directory. It records what was
decided for the colors and why, so that a later change does not undo a choice by
accident. The [README](README.md) explains how to use them.

- **Palettes**, in `palettes/`, are for interfaces and code.
- **Terminal color schemes**, in `terminal/`, have 16 colors.

## 🧭 Rules for both

- The YAML files are the only source. Everything else is generated: change the
  YAML, then run the script again. Git ignores generated files, through
  [.gitignore](.gitignore).
- Distances between colors are measured in OKLab, and contrast with the WCAG
  formula.
- The owner judges colors by eye, and that judgment wins over a better number.
- The owner does not like olive. Do not let a yellow, a green, or a gray turn
  olive by accident. The hue named `olive` in Iris and Retina is on purpose.
- Themes and settings of other programs belong to the owner. Do not change them
  without being asked.

## 🎨 Palettes

### 📁 Files

| File                                    | Purpose                                               |
| --------------------------------------- | ----------------------------------------------------- |
| [palettes/](palettes)                   | One directory per palette, with its YAML file         |
| [convert.sh](palettes/convert.sh)       | Converts one palette to one format                    |
| [export.sh](palettes/export.sh)         | Writes every palette in every format, beside its YAML |
| [build-page.sh](palettes/build-page.sh) | Builds `palettes.data.js` for the page                |
| [palettes.html](palettes/palettes.html) | Compares the palettes                                 |

### 🧭 Decisions

#### Reference palettes keep their original colors

Chakra, Open Color, Radix, and Tailwind are there to compare with, so their
`colors` must stay exactly like the originals. Only `semantic` and `syntax` are
ours. In Open Color, the light text colors use darker steps than before, because
code was too pale.

#### Iris has eight hues at equal distances

It is made for the human eye. The hues are as far apart as possible, start from
red, and are named after what they look like. More hues were tried, up to 16,
but neighbors became too similar.

At the same step, every family has the same luminance, so a step gives the same
contrast in every color. Yellow looks olive at that luminance, so Iris has no
yellow.

#### Retina has fourteen hues that look like their names

Equal distances pull hues away from their names, so Retina does not have them.
Its yellow is lighter than the other hues, with dark text on its solid color,
because a darker yellow is not yellow. Red and the grays are the same as in
Iris.

#### Code colors are references

`syntax` is written once, and each color points to a semantic color, such as
`semantic.blue.fg`. The same path gives the right color in light and dark mode,
and a change in `semantic` reaches the code too.

`comment` uses `fg.subtle`, or `fg.muted` in the palettes where the subtle gray
is hard to read.

#### Every palette has an accent

`accent` names one of the semantic colors. The owner chose these defaults:

| Palette                             | Kind                           | Accent |
| ----------------------------------- | ------------------------------ | ------ |
| Iris                                | Our own: equal distances       | `cyan` |
| Retina                              | Our own: hues like their names | `teal` |
| Cairo Noon                          | Our own                        | `teal` |
| Chakra, Open Color, Radix, Tailwind | References                     | `teal` |

White text on a solid teal has less than 4.5:1 in the four reference palettes,
and only 2.6:1 in Open Color. The owner knows this and chose to keep it.

### 🔧 Changing a palette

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

4. Update this file, the README, and the comment at the top of the YAML file, if
   a decision changed. A new palette also goes in the list in `build-page.sh`.

## 🖥️ Terminal color schemes

**Pupil** is the only scheme. It has six colors (red, green, yellow, blue,
magenta, and cyan), black, and white, each regular and bright. It comes in light
and dark mode, with five gray temperatures: cold, cool, neutral, warm, and hot.

### 📁 Files

| File                                              | Purpose                                            |
| ------------------------------------------------- | -------------------------------------------------- |
| [pupil.yaml](terminal/pupil/pupil.yaml)           | The colors. This is the only place to change them. |
| [build-terminal.sh](terminal/build-terminal.sh)   | Builds `terminal.data.js` for the page             |
| [terminal.html](terminal/terminal.html)           | Previews every mode and temperature                |
| [export-terminal.sh](terminal/export-terminal.sh) | Writes theme files for five terminals              |

The `test-terminal` command in `~/bin` shows the colors and the font of the
terminal that it runs in. It works with any theme.

Never edit `terminal.data.js` or an exported theme by hand. The next build or
export replaces it.

### 🎯 Goals

1. Colors are easy to tell apart, as the human eye sees them.
2. Text is comfortable to read for a long time.
3. The result looks good. The owner judges this by eye in a real terminal, and
   that judgment wins over a better number.

### 🧭 Decisions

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

### 📏 Current values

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

### 🚫 Tried and rejected

- **Twelve hues of equal clarity.** In this scheme, called Retina, each bright
  color was the next hue: bright red was orange, for example. Colors looked
  mixed up, and bold text changed hue in terminals that draw bold as bright. It
  was removed. The Retina palette for interfaces is something else.
- **Colors chosen for color blindness.** This made dark cyan too dark. The owner
  does not need it, so cyan is light again.
- **Olive yellows** in light mode, and a **cyan close to black**.

### 📤 Exported themes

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

### 🔧 Changing a color

1. Edit `terminal/pupil/pupil.yaml`. Change a color in `colors`, or point a role
   in `semantic` to another step. Apply a gray change to all five temperatures.
2. Check the contrast and distance against the table above.
3. Rebuild the page data and the themes:

   ```bash
   ./terminal/build-terminal.sh
   ./terminal/export-terminal.sh
   ```

4. Run `test-terminal` in a terminal that uses Pupil. Add `-a` to see every text
   color on every background.
5. Update this file, and the comment at the top of `pupil.yaml`, if a decision
   or a number changed.
