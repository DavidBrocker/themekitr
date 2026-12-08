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
| russet-drake    | dark  | \#002820 | \#E4F3EF | \#00B1C0 | \#1BA969 | \#698F87 | \#CA7F5C |
| velvet-moth     | dark  | \#251D2E | \#F0EDF5 | \#F487E7 | \#91A5D7 | \#8D8794 | \#DF7A64 |
| cobalt-heron    | dark  | \#002C33 | \#E0ECEE | \#DE70B9 | \#9B9F33 | \#607F85 | \#DF8268 |
| ember-fern      | dark  | \#361624 | \#ECE4E6 | \#91B740 | \#25B0D9 | \#97878D | \#D58770 |
| lichened-crag   | dark  | \#2D232E | \#EFE8F0 | \#CDA31A | \#00A699 | \#88748B | \#C86C57 |
| gloaming-raven  | dark  | \#361F2B | \#F8ECF1 | \#89A122 | \#009DBB | \#967F89 | \#C98160 |
| sodium-moraine  | dark  | \#2D1F07 | \#E6DFD8 | \#4AA7D9 | \#2EA6B2 | \#877A6B | \#C36E2D |
| twilit-foxglove | dark  | \#192317 | \#E0E6DF | \#CD75D7 | \#AF9DF6 | \#748571 | \#CD8962 |
| quiet-tide      | light | \#EFF4ED | \#2A3128 | \#893795 | \#574E8D | \#596656 | \#994200 |
| opal-kestrel    | light | \#EEF8FF | \#1C2F38 | \#445FA8 | \#007077 | \#4F6572 | \#923F00 |
