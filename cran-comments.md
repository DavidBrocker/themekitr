## R CMD check results

0 errors | 0 warnings | 1 note

* This is a new release.

## Notes for reviewers

* `random_theme()`, `theme_rand()` and the `scale_*_rand()` functions call
  `set.seed()` on purpose. A theme's name is hashed into a seed, so the same
  name rebuilds the same palette on any machine; that is the package's main
  feature. The caller's random number state (`.Random.seed`) is saved before
  and restored on exit, so the user's RNG stream is left as it was.
* By default `generate_theme()` writes the `.rstheme` file under
  `tools::R_user_dir("themekitr", "data")`. Examples, tests and vignettes write
  only to `tempfile()`.
* Examples that install a theme into RStudio or open the addin are wrapped in
  `if (interactive() && rstudioapi::isAvailable())`, because they need a
  running RStudio session.

## Test environments

* local: Ubuntu 24.04, R 4.3.3
* win-builder: R-devel (to run before submission)
* mac-builder: R-release (to run before submission)
