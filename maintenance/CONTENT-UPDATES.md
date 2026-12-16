# Future content updates

## One-time setup

Content editors need access to the GitHub repository and its Netlify QA branch
site. They can edit source files in GitHub or with a local text editor, then push
the branch. Docker, R, Python, and Quarto are not required on their computers.

Maintainers who want a local preview can clone the repository, install Docker
Desktop with Linux containers (WSL 2 on Windows), and wait for **Engine running**.
Internet access is needed for the first image build. Check `CHANGELOG.md` before
publishing.

Use the RStudio helper below, or open a terminal in the checkout and run
`docker compose build book`. You can edit in RStudio, VS Code, or another editor;
Docker provides the R/Python/Quarto versions used to render the book.

## Using RStudio for optional local preview

1. Open `sab-quarto.Rproj` from the downloaded/cloned folder.
2. Edit the QMD files, CSVs, or figures, then **save your changes**. The helper reads
   saved files on disk, not unsaved editor tabs.
3. In the RStudio **Console** (not Terminal), run:

   ```r
   source("scripts/preview.R")
   ```

   Alternatively, open `scripts/preview.R` and click **Source** to run the whole file.
4. Wait for **Preview ready: http://localhost:8000**. The helper opens your browser;
   if it does not, open that address yourself. Review the changed pages and tables.
5. After saving more edits, run the same command again. There is no automatic
   live reload; each invocation renders the complete book. Refresh any existing
   browser tab if it still shows the previous page.

The helper checks Docker, builds the environment on first use or when build inputs
change, renders, checks local links/assets, and starts preview in the background.
Later content-only edits reuse the image. The first build can take several minutes.
You do not need to run `renv::restore()` or install the project's packages locally.
Your RStudio installation still needs its usual R interpreter; the helper uses
base R, and all book computation happens inside Docker.

**Use the helper instead of RStudio's usual Render/Preview buttons.** Those buttons
have not been redirected to Docker. Opening the project defaults to the Docker
workflow and no longer activates a host renv library automatically.

The preview is temporarily stopped while rebuilding/rendering so it cannot serve
partially written output. If a build, render, or check fails, it stays stopped and
the Console explains the failure. Fix the error and rerun the helper; do not publish
the failed run's `_book`. An already open browser tab can retain its previously
loaded page until refreshed.

To stop preview when finished, run:

```r
source("scripts/stop-preview.R")
```

This stops only this project's preview service. It keeps content, generated HTML,
and the Docker image. Closing RStudio alone does not stop the background preview.
Nothing is committed, pushed, or published by either helper.

If Docker is not found, install/start Docker Desktop and restart RStudio so it sees
the updated PATH. If the engine is unavailable, wait for **Engine running** and
retry. If port 8000 is occupied by another program, stop that program or ask the
project maintainer for help; the helper will not stop unrelated services.

## Every update

1. Create a QA branch from `main`, or update the current QA branch. Preserve
   uncommitted work and pull the team's changes if working locally.
2. Edit `index.qmd` or the relevant `content/*.qmd`. Preserve cross-reference labels
   such as `#tbl-...`, `#fig-...`, and `@...` unless changing references intentionally.
3. Update tables in `content/data/Table*.csv`, retaining required column names.
   Editing tracking spreadsheets alone does not update published tables.
4. Update figures in `content/images/` and corresponding captions/dates as needed.
5. Commit and push only the intended source changes. For a local checkout:

   ```powershell
   git diff --stat
   git add index.qmd content _quarto.yml references.bib style.css
   git diff --cached --stat
   git commit -m "Update PEI restoration plan content"
   git push
   ```

   The staging command is an example; stage only files you changed. Do not stage
   `_book/`; GitHub Actions updates it after a successful render.
6. In GitHub Actions, wait for **Render QA branches** to pass and for its rendered
   output commit to appear on the branch. If rendering fails, fix the source and
   push again. The previous Netlify branch site stays in place.
7. Open the Netlify branch URL and review the changed chapters, tables, figures,
   links, and navigation. When approved, merge the branch into `main` manually.
   The merge carries both source and rendered HTML.

Maintainers may use `source("scripts/preview.R")` or `docker compose run --rm book`
for a local preview before pushing. The local helper never commits or publishes.

Never edit `_book` directly. Edit references in `references.bib`, navigation in
`_quarto.yml`, and table formatting in `content/Rscripts/table_formatting.R`.
The `.ipynb` files and `summary/` are not sources for the configured Quarto book.
Ordinary content changes do not require dependency upgrades. The RStudio helper
detects changes to the image inputs and rebuilds automatically. Terminal users
must rebuild after changes to `Dockerfile`, `renv.lock`, or `docker/requirements.lock.txt`.

## Live data

Two unused API chunks are temporarily disabled because the PEI integration is
broken. A successful build today does not prove a live data refresh. Published PEI
numbers and CSVs are still manual inputs. Once the endpoint/watershed are confirmed,
a maintainer must remove both `eval: false` options, connect the intended values to
the text/tables, and verify results. Executable chunks will then run on every render.
An API outage should fail visibly; do not silently publish stale replacement data.

## Netlify

The repository specifies the root base directory, `_book` as the publish directory,
and a command that only checks `_book/index.html` exists. The custom ignore command
skips QA branch and Deploy Preview builds for source-only commits; Netlify publishes
after GitHub Actions commits changed `_book/` files. Production builds retain their
previous behavior. Keep the existing GitHub connection and branch deploy settings.
Netlify serves committed HTML without rendering Quarto or installing Python.
Python's lock lives under `docker/` to avoid root `requirements.txt` autodetection.
File settings override corresponding dashboard settings; account settings have not
been verified.

## Recovery

For a bad deployment, use Netlify rollback or revert the associated commit,
including `_book`, and push the revert. Rerendering old source against changed live
data is not an exact rollback.

If an Actions render fails, inspect its log, fix the source, and push again. No
generated commit is made on failure, so the earlier branch site remains live.

If Docker cannot reach its engine, use the system-tray **Quit Docker Desktop**,
reopen it, and wait for the engine. Closing the window alone may leave the backend
running. Persistent errors may need a Docker/WSL update or computer restart. Avoid
factory reset, which can remove unrelated Docker data.
