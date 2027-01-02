# Plotting

MacroModelling.jl integrates a comprehensive plotting toolkit based on [StatsPlots.jl](https://github.com/JuliaPlots/StatsPlots.jl). The plotting API is exported alongside the modelling macros, enabling visualization of impulse responses, simulations, conditional forecasts, model estimates, variance decompositions, and policy functions immediately after model definition. All plotting functions are implemented in the `StatsPlotsExt` extension, which loads automatically when importing or using StatsPlots.

## Available Plotting Functions

MacroModelling.jl provides several plotting functions for analyzing and visualizing model behavior:

- **[Impulse Response Functions (IRF)](plot_irf.md)**: Visualize the dynamic response of endogenous variables to exogenous shocks using `plot_irf`
- **[Policy Functions](plot_solution.md)**: Plot the relationship between state variables and endogenous variables using `plot_solution`
- **[Solution Errors](plot_solution_error.md)**: Plot how far the solution is from solving the model equations using `plot_solution_error`
- **[Conditional Forecasting](plot_conditional_forecast.md)**: Generate model projections conditional on future paths for endogenous variables or exogenous shocks using `plot_conditional_forecast`
- **[Conditional Variance Decomposition](plot_conditional_variance_decomposition.md)**: Visualize the forecast error variance decomposition (FEVD) showing shock contributions to variable variance using `plot_conditional_variance_decomposition` (also available as `plot_fevd`)
- **[Model Estimates](plot_model_estimates.md)**: Display filtered or smoothed estimates of endogenous variables and exogenous shocks, with optional shock decomposition and unconditional forecasts using `plot_model_estimates` (also available as `plot_shock_decomposition`)

## Plotting Backends

The plots are drawn by a backend. [GR](https://github.com/jheinen/GR.jl) is the default and produces static figures. [PlotlyJS](https://github.com/JuliaPlots/PlotlyJS.jl) produces interactive figures: hovering over a line shows its values, and dragging with the mouse zooms into a panel. All plotting functions work with both backends.

PlotlyJS.jl is not installed together with StatsPlots.jl and has to be added once:

```julia
import Pkg; Pkg.add("PlotlyJS")
```

The function `plotlyjs_backend` selects PlotlyJS for all following plots and `gr_backend` switches back to GR:

```julia
using MacroModelling
import StatsPlots

@model RBC begin
    1 / c[0] = (β / c[1]) * (α * exp(z[1]) * k[0]^(α - 1) + (1 - δ))
    c[0] + k[0] = (1 - δ) * k[-1] + q[0]
    q[0] = exp(z[0]) * k[-1]^α
    z[0] = ρ * z[-1] + std_z * eps_z[x]
end

@parameters RBC begin
    std_z = 0.01
    ρ = 0.2
    δ = 0.02
    α = 0.5
    β = 0.95
end

plotlyjs_backend()

plot_irf(RBC)

gr_backend()
```

In VS Code and in Jupyter notebooks the figures show up in the plot pane or below the cell. In the Julia REPL, PlotlyJS opens them in a separate window.

### Saving Interactive Plots

With `save_plots_format = :html` each figure is saved as a web page which keeps the interactivity. It can be opened in any browser (an internet connection is needed to load the Plotly library):

```julia
plotlyjs_backend()

plot_irf(RBC, show_plots = false, save_plots = true, save_plots_format = :html)
```

The other formats are `:pdf` (default), `:png`, `:svg`, `:eps`, and `:json`. The format `:ps`, which GR supports, is not available with PlotlyJS.

### Differences to GR

- A figure has one legend, in the place of the GR legend and with the same entries, title, and columns. It is drawn as part of the figure: clicking on it does not hide lines.
- The marker for conditions in conditional forecasts is a pentagon instead of a star.
- `plot_attributes` are passed to Plots.jl for both backends, but not every attribute has an effect in Plotly. The margins around the panels are larger by default.
