# Theme Gallery

[`random_theme()`](https://davidbrocker.github.io/themekitr/reference/random_theme.md)
grows a whole palette from a two-word name, so a name is all you need to
share a theme. Call it with no name and it coins one for you from 64
adjectives and 64 nouns, which gives 4,096 names to shuffle through.

Each panel below is a quick preview built from the six role colors a
name produces: background, foreground, two accents, the muted comment
color and the error color. The real `.rstheme` derives every other
selector from these six, so the full theme in RStudio will have more
going on than a preview can show.

## Dark themes

![Eight dark editor previews, one per theme name, each showing a short
dplyr pipeline in that theme's
colors.](gallery_files/figure-html/dark-1.png)

Try any of them with `random_theme("russet-drake", apply = TRUE)`.

## Light themes

![Four light editor previews in the same layout as the dark
ones.](gallery_files/figure-html/light-1.png)

Light themes come from the same names with `dark = FALSE`.

## What changed in v2

Version 2 of the generator leaves every dark theme exactly as v1 made
it. Light themes got darker accent, comment and error colors, because in
v1 about half of them fell short of the 4.5:1 contrast that text needs
to stay easy to read. Here are two names side by side, v1 on the left
and v2 on the right.

![Two light themes shown twice each: the v1 version on the left and the
darker-accented v2 version on the
right.](gallery_files/figure-html/v1-v2-1.png)

Need a light theme exactly as v1 made it? Pass `version = "v1"`.

## The colors behind each name

| name            | mode  | bg       | fg       | accent   | accent2  | muted    | error    |
|:----------------|:------|:---------|:---------|:---------|:---------|:---------|:---------|
| russet-drake    | dark  | \#002820 | \#e4f3ef | \#00b1c0 | \#1ba969 | \#698f87 | \#ca7f5c |
| velvet-moth     | dark  | \#251d2e | \#f0edf5 | \#f487e7 | \#91a5d7 | \#8d8794 | \#df7a64 |
| cobalt-heron    | dark  | \#002c33 | \#e0ecee | \#de70b9 | \#9b9f33 | \#607f85 | \#df8268 |
| ember-fern      | dark  | \#361624 | \#ece4e6 | \#91b740 | \#25b0d9 | \#97878d | \#d58770 |
| lichened-crag   | dark  | \#2d232e | \#efe8f0 | \#cda31a | \#00a699 | \#88748b | \#c86c57 |
| gloaming-raven  | dark  | \#361f2b | \#f8ecf1 | \#89a122 | \#009dbb | \#967f89 | \#c98160 |
| sodium-moraine  | dark  | \#2d1f07 | \#e6dfd8 | \#4aa7d9 | \#2ea6b2 | \#877a6b | \#c36e2d |
| twilit-foxglove | dark  | \#192317 | \#e0e6df | \#cd75d7 | \#af9df6 | \#748571 | \#cd8962 |
| quiet-tide      | light | \#eff4ed | \#2a3128 | \#893795 | \#574e8d | \#596656 | \#994200 |
| opal-kestrel    | light | \#eef8ff | \#1c2f38 | \#445fa8 | \#007077 | \#4f6572 | \#923f00 |
