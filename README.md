# tianlinliu.com

Source of my personal website, [tianlinliu.com](https://tianlinliu.com). It is built with [Jekyll](https://jekyllrb.com).

## Run it locally

```sh
bundle install
bundle exec jekyll serve
```

Then open <http://localhost:4000>.

A push to `main` builds and publishes the site through GitHub Actions (`.github/workflows/jekyll.yml`). The `_site` folder is only local output, so git ignores it.

## Where things are

| What | Where |
| --- | --- |
| Homepage | `about.md` |
| Publications | `publications.md`, with BibTeX files in `files/bibFiles/` |
| CV | `files/Tianlin_Liu_CV.pdf` (`/cv` redirects to it) |
| Blog posts | `_posts/YYYY-MM-DD-title.md` |
| Blog list | `archive.md` |
| References cited in posts | `_bibliography/references.bib` |
| Colours for light and dark mode | `_sass/_variables.scss` |

## Writing a post

```yaml
---
layout: post
title: My title
description: "One sentence. Used on the blog list, in search results and in the RSS feed."
---
```

- **Math:** `$...$` and `$$...$$`. Write `_` as it is, never `\_`. MathJax loads only on posts that use math.
- **Citations:** `{% citep key %}` gives (Author, Year) and `{% citet key %}` gives Author (Year). End the post with `{% bibliography --cited %}`.
- **Theorem-style boxes:** `{% begin_def label:foo Title %} ... {% end_def %}`, and `{% ref foo %}` to refer to one. See `_plugins/latex_envs.rb`.
- **Click-to-zoom images:** `![Description](/assets/image/foo.png){:.glightbox}`.
- **If you rename a post,** list its old address under `redirect_from:`.

## Credits

Based on the [Forever Jekyll](https://github.com/forever-jekyll/forever-jekyll.github.io) theme (ISC license, see `LICENSE`).
