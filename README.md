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

`generate_plots.jl` creates the plots in `src/assets`. Run it from the MacroModelling.jl folder:

```bash
julia --project=docs docs/generate_plots.jl
```

## Publication

The Documentation workflow of MacroModelling.jl checks out the default branch of this repository, builds the documentation, and deploys it for each release tag.
