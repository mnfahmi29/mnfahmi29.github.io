# mnfahmi29.github.io

Personal website of Muhammad Nur Fahmi, MD, built with [Quarto](https://quarto.org) and published by GitHub Pages.

You edit Markdown (`.qmd`) files, commit, and push. GitHub renders the site and publishes it to **https://mnfahmi29.github.io/** in about two minutes. You never touch HTML, and there's no server to look after.

---

## 1. One-time setup

### Install the tools (on your computer)

1. **Git**: <https://git-scm.com/downloads>
2. **Quarto**: <https://quarto.org/docs/get-started/> (version 1.4 or newer)
3. An editor. **VS Code** with the Quarto extension, or **RStudio**. Both have a live preview button.

### Create the repository

The repository **must** be named `USERNAME.github.io` (here: `mnfahmi29.github.io`). That name is what makes it your user site at the root URL.

1. On GitHub: **New repository** → name it `mnfahmi29.github.io` → Public → **don't** add a README → Create.
2. On your computer, in this folder:

   ```bash
   git init -b main
   git add .
   git commit -m "First version of the site"
   git remote add origin https://github.com/mnfahmi29/mnfahmi29.github.io.git
   git push -u origin main
   ```

### Turn on GitHub Pages

1. On GitHub, open the repo → **Settings** → **Pages**.
2. Under **Build and deployment → Source**, choose **GitHub Actions**.
3. Go to the **Actions** tab. The *Publish site* workflow runs on every push. When it's green, the site is live.

If your GitHub username isn't `mnfahmi29`, search the project for `mnfahmi29` and replace it (mainly `_quarto.yml`, `robots.txt` and the link files).

---

## 2. Preview on your computer

```bash
quarto preview
```

This opens the site in your browser and reloads it every time you save a file. Press `Ctrl+C` to stop. Nothing is published until you push.

---

## 3. Where everything lives

```
_quarto.yml               site settings: title, menu, footer, social preview, URL
index.qmd                 homepage
about.qmd                 longer personal story
interests.qmd             clinical & research interests
cv.qmd                    short web CV        → files/cv.pdf is the full PDF
contact.qmd               contact details
projects/                 one folder per project
  index.qmd               the Projects page (lists folders automatically)
  _template/              copy this to start a new project
  spindle-ai/notes/       dated lab notebook for Spindle AI
publications/
  publications.bib        ← all publications live here (BibTeX)
posts/                    the blog ("Writing"), one folder per post
  _template/
talks/                    talks, lectures, workshops, one folder each
  _template/
files/                    PDFs and downloads (cv.pdf, papers/, slides/)
assets/images/            portrait, favicon, social preview image
assets/fonts/             self-hosted IBM Plex fonts
styles/site.scss          colours, fonts, spacing: the whole look
_templates/               how lists of projects/posts/talks are displayed
_includes/links-inline.md the row of profile links (homepage + contact)
_extensions/publications/ turns the .bib file into the publication list
.github/workflows/        the automatic build & deploy
```

Folders and files starting with `_` are never published as pages (so `_template` folders are safe).

---

## 4. Everyday editing

### Change text
Open the `.qmd` file, edit, save, check with `quarto preview`, then:

```bash
git add .
git commit -m "Update about page"
git push
```

### Add a blog post
1. Copy `posts/_template/` → `posts/2027-01-my-post-title/`
2. Edit `index.qmd`: title, date, description, categories. Remove `draft: true` when ready.
3. Put any images in the same folder.
4. Push. The post appears on the Writing page, on the homepage, and in the RSS feed (`/posts/index.xml`).

You don't need to blog often. The site looks complete with two or three posts.

**Clinical stories:** never include names, dates, places, rare diagnoses or anything that could identify a patient or colleague. Change details or combine cases, and say so.

### Add a project
1. Copy `projects/_template/` → `projects/my-project/`
2. Edit the front matter:
   - `group: research` or `group: community` (which section it appears in)
   - `order:` lower numbers appear first
   - `featured: true` to show it on the homepage (keep about three featured)
   - `status`, `role`, `years`, `image` (thumbnail in the same folder)
3. Write the page: background, methods, figures, results, links.

### Add a Spindle AI lab note
Copy `projects/spindle-ai/notes/_TEMPLATE.qmd` to `projects/spindle-ai/notes/2026-12-02-short-title.qmd`, fill it in, and push. It appears in the *Lab notebook* list on the project page. The same pattern works for any other project: add a `notes/` folder and copy the `listing:` block from `projects/spindle-ai/index.qmd`.

### Add a publication
Add a BibTeX entry at the top of `publications/publications.bib`. You can export BibTeX from Zotero, Google Scholar, or PubMed (via a citation manager). The list and the year headings update themselves.

```bibtex
@article{fahmi2027glioma,
  author   = {Fahmi, Muhammad Nur and Lastname, First and Senior, Author},
  title    = {Title exactly as published},
  journal  = {Journal Name},
  year     = {2027},
  volume   = {10}, number = {2}, pages = {1--10},
  doi      = {10.xxxx/xxxxx},
  pmid     = {12345678},
  pdf      = {/files/papers/fahmi2027glioma.pdf},
  code     = {https://github.com/mnfahmi29/...},
  keywords = {selected}
}
```

- `keywords = {selected}` also shows it on the homepage (the newest three are shown).
- Optional link fields: `pdf`, `slides`, `poster`, `code`, `data`, `project`, `pmcid`, `preprint`, `video`.
- `pubstate = {in preparation}` (or `submitted`, `in press`) shows that label instead of a year.
- Your surname is bolded automatically (`pub-highlight` in `_quarto.yml`).
- Only post PDFs you're allowed to share (check the journal's policy, e.g. on Sherpa Romeo).

### Add a talk or teaching material
Copy `talks/_template/` → `talks/2027-event-name/`, fill in `kind`, `event`, `location`, `date`, and put the slides PDF in the same folder with `slides: slides.pdf`.

### Update the CV
Replace `files/cv.pdf` (keep the name so links don't break), then update `cv.qmd` if needed.

### Change the menu
Edit `website: navbar:` in `_quarto.yml`.

### Change colours or fonts
Edit the variables at the top of `styles/site.scss`. `$accent` re-colours links and highlights across the site.

---

## 5. Things to replace before sharing the site

Everything you need to check is marked `TODO(you)` in the source files. To list them all:

```bash
grep -rn "TODO(you)" --include="*.qmd" --include="*.yml" --include="*.md" --include="*.bib" --include="*.svg" .
```

On the rendered site, example entries carry a small **Example — replace** tag, and gaps only you can write are shown in yellow boxes on the About page.

Checklist:

- [x] **Portrait**: `assets/images/portrait.jpg`. To change it, replace that file with another square photo (~600×600) of the same name
- [ ] **About page**: why you chose medicine; interests outside medicine (yellow boxes)
- [ ] **Affiliation/role line** on the homepage
- [ ] **ORCID, Google Scholar, institutional profile**: `_includes/links-inline.md`, `contact.qmd`, `publications/index.qmd`
- [ ] **Publications**: delete the two `placeholder = {true}` examples; check author lists
- [ ] **Talks**: three entries marked `placeholder: true` are examples
- [ ] **Posts**: the three posts are samples. Rewrite them in your own words or delete them.
- [ ] **Project details**: roles, collaborators, years, Glioma AI cohort numbers (repository links come from your CV)
- [ ] **Spindle AI**: results are unpublished. Confirm with your group that they can be public. Lab note dates are illustrative.
- [ ] **CV PDF**: it contains your WhatsApp number. Remove it from the public copy if you prefer.
- [ ] **Teaching video series**: add the real date, a link if public, and co-authors (`talks/2026-msk-tumour-video-series/`)
- [ ] **Community projects**: add a photo each (with permission from the people in it)

---

## 6. Troubleshooting

- **The Action failed (red ✗):** open it in the Actions tab and look at the *Render site* step. It's usually a typo in the YAML front matter: check the colons, quotes and indentation.
- **The site didn't change:** wait two minutes and hard-refresh (`Ctrl+Shift+R`).
- **A 404 at the root URL:** check Settings → Pages → Source is *GitHub Actions*, and that the repo is named exactly `mnfahmi29.github.io`.
- **Custom domain later:** add it under Settings → Pages, then update `site-url` in `_quarto.yml` and `robots.txt`.

## Design notes

- White background, one accent colour (`#1C4F8A`) and one quiet grey, both above WCAG AA contrast on white.
- IBM Plex Sans / Plex Mono, self-hosted (no Google Fonts requests).
- No custom JavaScript. Search is turned off to keep pages light; turn it on with `search: true` in `_quarto.yml` once there's enough writing to search.
- Sitemap, RSS, Open Graph/Twitter previews, canonical URLs and the favicon are produced automatically from `_quarto.yml`.
