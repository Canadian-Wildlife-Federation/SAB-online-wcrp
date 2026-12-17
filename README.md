# Northeastern PEI Watershed Connectivity Restoration Plan

This Canadian Wildlife Federation project publishes a **Quarto book**. Edit the
source on a QA branch and push it to GitHub. GitHub Actions renders the book in
Docker, commits `_book/` to that branch, and Netlify updates its branch site.
Review that site before manually merging the branch into `main`. Content editors
do not need Docker, R, Python, or Quarto on their computers.

GitHub Actions reuses a private renderer image from GitHub Container Registry for
content updates. It builds a new image only when the Docker build inputs change:
`Dockerfile`, `.dockerignore`, `compose.yaml`, `renv.lock`, or
`docker/requirements.lock.txt`. The book itself is still rendered on every source
update.

The Docker build and all ten chapters have been validated locally. Visual review
and the first Netlify deployment remain user steps; see the
[validation record](maintenance/CHANGELOG.md).

## QA branch updates

1. Create or update a branch from `main`, and edit the source files listed below.
2. Commit and push only the source changes. Do not edit or stage `_book/`.
3. Wait for **Render QA branches** in GitHub Actions to finish. It commits the
   validated HTML back to the same branch if the output changed.
4. Review the branch URL in Netlify, then merge to `main` when approved. The merge
   includes the generated HTML; no local render is required.

If rendering fails, GitHub Actions does not commit output, and the previous branch
site remains available. See the [content update guide](maintenance/CONTENT-UPDATES.md)
for the full workflow.

## Optional local build and review

### From RStudio

Start Docker Desktop with Linux containers, open `sab-quarto.Rproj`, and save your
content edits. In RStudio's **Console**, run:

```r
source("scripts/preview.R")
```

The helper prepares Docker when needed, renders and checks the book, and opens
<http://localhost:8000>. Run the same command again after saving further edits.
You can also open `scripts/preview.R` and click **Source**. Use this helper instead
of RStudio's normal Render/Preview buttons, which use local software.

To stop the background preview:

```r
source("scripts/stop-preview.R")
```

The helper needs only base R on the host. Opening the project no longer activates
a local renv environment automatically. See the [RStudio guide](maintenance/CONTENT-UPDATES.md#using-rstudio-recommended-for-rstudio-users).

### From a terminal

Start Docker Desktop with Linux containers. Open PowerShell in this folder:

```powershell
docker compose build book
docker compose run --rm book
docker compose up preview
```

Open <http://localhost:8000>. Stop preview with Ctrl+C, then `docker compose down`.
Build the image on first setup and after dependency changes; text edits only need
rendering. Local R, Python, Quarto, and RStudio versions are not used by these commands.

## Content sources

| Content | Source |
| --- | --- |
| Executive summary | `index.qmd` |
| Chapters/appendices | `content/*.qmd` listed in `_quarto.yml` |
| Tables | `content/data/Table*.csv` |
| Maps/figures | `content/images/` |
| References | `references.bib` |
| Navigation/settings | `_quarto.yml` |
| Table formatting | `content/Rscripts/table_formatting.R` |

Do not edit `_book/` directly. Notebook copies and `summary/` are not sources for
the configured book. Tracking spreadsheets do not automatically update the CSVs.

The broken PEI API integration is temporarily disabled. Its unused chunks do not
supply the currently displayed figures. Once repaired, APIs should refresh on each
render; caching/freezing are disabled.

Read the [content update guide](maintenance/CONTENT-UPDATES.md),
[container maintenance guide](maintenance/CONTAINER.md),
[project assessment](maintenance/PROJECT-ASSESSMENT.md), and
[change log](maintenance/CHANGELOG.md).
