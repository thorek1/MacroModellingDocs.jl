# To build locally, clone this repository into the docs/ folder of MacroModelling.jl
# and run from the MacroModelling.jl folder:
# using Pkg
# Pkg.activate("docs/")
# Pkg.instantiate()

using Documenter
using MacroModelling
import Enzyme, ForwardDiff, Mooncake, Optim, StatsPlots, Turing
using DocumenterCitations

bib = CitationBibliography(
    joinpath(@__DIR__, "src", "refs.bib");
    style=:authoryear
)

# Parts of the doctest output that are not compared. Documenter applies a filter only
# if it matches both the expected and the actual output.
doctest_filters = [
    # model setup messages (timings and model summary) before the result; can match nothing
    r"\A(?:[^\n]* seconds\n|Model: [^\n]*\n(?:[^\n]*\n)*?Parameters: +\d+\n(?:Calibration\nequations: +\d+\n)?)*",
    # numerical noise around zero
    r"-?\b(?:0\.0\b|\d(?:\.\d+)?e-(?:[89]|\d\d)\b)" => "0.0",
    # digits beyond the 10th decimal
    r"(\.\d{10})\d+" => s"\1",
    # column padding
    r" +" => " ",
]

# Create the plots in src/assets again, so that the pictures correspond to the current
# version of the package. This runs in a separate Julia process from the folder which
# contains docs/ (generate_plots.jl uses paths relative to it). Set the environment
# variable DOCS_SKIP_PLOTS=true to use the committed pictures for a quicker build.
if get(ENV, "DOCS_SKIP_PLOTS", "false") != "true"
    plot_script = joinpath(@__DIR__, "generate_plots.jl")
    run(Cmd(`$(Base.julia_cmd()) --project=$(@__DIR__) $plot_script`, dir = dirname(@__DIR__)))
end

# doctest(MacroModelling, fix=true)

makedocs(
    sitename = "MacroModelling.jl",
    authors = "Thore Kockerols",
    doctest = true,
    # doctest = false,
    doctestfilters = doctest_filters,
    # draft = true,
    format = Documenter.HTML(size_threshold = 204800*10),
    modules = [
        MacroModelling,
        Base.get_extension(MacroModelling, :EnzymeExt),
        Base.get_extension(MacroModelling, :ForwardDiffExt),
        Base.get_extension(MacroModelling, :MooncakeExt),
        Base.get_extension(MacroModelling, :OptimExt),
        Base.get_extension(MacroModelling, :StatsPlotsExt),
        Base.get_extension(MacroModelling, :TuringExt),
    ],
    pages = [
        "Introduction" => "index.md",
        "Tutorials" => [
            "Installation" => "tutorials/install.md",
            "Write your first simple model - RBC" => "tutorials/rbc.md",
            "Work with a more complex model - Smets and Wouters (2003)" => "tutorials/sw03.md",
            "Calibration / method of moments (for higher order perturbation solutions) - Gali (2015)" => "tutorials/calibration.md",
            "Estimate a model using gradient based samplers - Schorfheide (2000)" => "tutorials/estimation.md",
        ],
        "Plotting" => [
            "Overview" => "plotting.md",
            "Impulse Response Functions" => "plot_irf.md",
            "Policy Functions" => "plot_solution.md",
            "Solution Errors" => "plot_solution_error.md",
            "Conditional Forecasts" => "plot_conditional_forecast.md",
            "Variance Decomposition" => "plot_conditional_variance_decomposition.md",
            "Model Estimates" => "plot_model_estimates.md",
        ],
        "Filters" => "filters.md",
        "Steady State" => "steady_state.md",
        "Shapley decompositions (higher order)" => "shapley_decompositions.md",
        "Speed Benchmarks" => "speed.md",
        "How-to guides" => [
            "Programmatic model writing using for-loops" => "how-to/loops.md",
            "Occasionally binding constraints" => "how-to/obc.md",
            "Parameters that change over time" => "how-to/break_points.md",
            "Modifying a model after definition" => "how-to/modify_equations.md",
            # "how_to.md"
            ],
        # "Model syntax" => "dsl.md",
        "API" => "api.md",
        "Glossary" => "glossary.md",
        "Index" => "call_index.md",
    ],
    warnonly = true,
    plugins=[bib]
)

# Documenter can also automatically deploy documentation to gh-pages.
# See "Hosting Documentation" and deploydocs() in the Documenter manual
# for more information.
deploydocs(repo = "github.com/thorek1/MacroModelling.jl.git")
