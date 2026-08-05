# Anatomy of a Generated Theme

[`quick_theme()`](https://davidbrocker.github.io/themekitr/reference/quick_theme.md)
and
[`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md)
take six colors. The `.rstheme` file they produce has ~574 selectors.
This page shows exactly which few things you’re actually setting, and
what happens to everything else.

## The six colors, in context

1\# derive the rest automatically quick\_2function( bg = 3“#16101a”, fg
= “#ece4e8”, accent = “#c17a9c” ) 4naem \<- “typo, flagged red”

Two roles don’t show up as a single highlighted token above, because
they *are* the rest of the snippet: `bg` is the whole panel behind
everything, and `fg` is the plain text color you’re reading right now
(the `quick_`, `(`, `=`, `,`, `)` characters, and `"#ece4e8"`).

bg

`generate_theme(bg = …)`

The editor canvas itself (`.ace_editor` background-color). Everything
else’s “darkness” is measured relative to this.

fg

`generate_theme(fg = …)`

Default text color (`.ace_editor` color) – variable names, punctuation,
most of what’s on screen.

1muted

`generate_theme(muted = …)`

Comment text color (`.ace_comment`). Also the closest anchor for the
gutter’s line-number text.

2accent

`generate_theme(accent = …)`

Keywords (`.ace_keyword`): `function`, `if`, `for`, `return`, and
friends.

3accent2

`generate_theme(accent2 = …)`

Mainly your **text selection** highlight, not a syntax token color –
worth knowing so you don’t expect it to tint a category of code text the
way `accent` does.

4error

`generate_theme(error = …)`

Invalid/malformed syntax highlighting (`.ace_invalid`) – the red flag
RStudio shows on broken code. You’ll rarely see this in normal use.

## What’s editable vs. what’s hard-set

Only those six parameters are yours to set directly. Everything else in
the ~574-selector file falls into one of two buckets:

### Derived (the other ~48 editor selectors)

Things like the gutter background, active-line highlight, fold widgets,
bracket-match borders, and the print margin aren’t independently
settable – they’re **positioned automatically**. For each one,
`themekitr` looks at where that selector’s color sat *relative to its
nearest role anchor* in the bundled base theme, and reproduces that same
relative position against *your* colors: an HCL (hue/chroma/lightness)
distance calculation, done once per selector, in the internal
[`derive_color()`](https://davidbrocker.github.io/themekitr/reference/derive_color.md)
function.

This is why supplying just `bg`/`fg`/`accent` still produces a fully
coherent theme – the ~48 “everything else” selectors and even the
optional `accent2`/`muted`/`error` roles (when you don’t set them) all
derive from whichever anchors you *did* provide.

### Passed through unchanged (terminal colors)

The 256-color terminal palette (`.xtermColor0` through `.xtermColor255`,
plus their background variants – 512 selectors, the bulk of the file) is
copied byte-for-byte from the base theme, regardless of what you pass to
[`generate_theme()`](https://davidbrocker.github.io/themekitr/reference/generate_theme.md).
Recoloring a legible 256-color terminal palette from six inputs is its
own hard problem, and not what this version does.

### Fixed (the base theme itself)

`base_theme` currently only accepts `"idle_fingers"` – one of RStudio’s
own built-in editor themes, bundled with the package. It’s the template
every derivation is measured against. A `base_theme` argument already
exists in the function signature for when more bases are added, but only
one ships today.

## Try it

``` r

# Only the three required colors -- accent2/muted/error all get derived
path <- generate_theme(name = "demo", bg = "#16101a", fg = "#ece4e8", accent = "#c17a9c")

# Open it and search for .ace_gutter or .xtermColor0 to see the difference
# between "derived" and "passed through" for yourself
file.edit(path)
```
