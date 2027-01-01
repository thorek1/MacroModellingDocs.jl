# MacroModellingDocs.jl

Source of the documentation of [MacroModelling.jl](https://github.com/thorek1/MacroModelling.jl). The published documentation is at <https://thorek1.github.io/MacroModelling.jl/stable>.

The documentation is kept in this repository to keep the download of the MacroModelling.jl package small. The docstrings are part of the package.

## Build the documentation locally

The build expects this repository in the `docs` folder of MacroModelling.jl:

```bash
git clone https://github.com/thorek1/MacroModelling.jl
cd MacroModelling.jl
git clone https://github.com/thorek1/MacroModellingDocs.jl docs
julia --project=docs -e 'using Pkg; Pkg.instantiate()'
julia --project=docs docs/make.jl
```

## Plots

`generate_plots.jl` creates the plots in `src/assets`. `make.jl` runs it before each build of the documentation (also in CI and for the publication), so that the pictures on the website correspond to the current version of the package. The build fails if the script fails, or if a picture which a page references does not exist. Pictures which the script does not regenerate are listed in a warning.

To skip this step and use the committed pictures, which makes a local build quicker:

```bash
DOCS_SKIP_PLOTS=true julia --project=docs docs/make.jl
```

To only create the plots, run the script from the MacroModelling.jl folder:

```bash
julia --project=docs docs/generate_plots.jl
```

The script also deletes files in `src/assets` which no page references.

## Publication

The Documentation workflow of MacroModelling.jl checks out the default branch of this repository, builds the documentation, and deploys it for each release tag.
