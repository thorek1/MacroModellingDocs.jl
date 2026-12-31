# API

This page lists all functions of the package with all their options. The table below helps to find the right one. In the Julia REPL, `?` followed by the name of a function shows the same text, e.g. `?get_irf`.

| Goal | Function |
|:---|:---|
| Define a model and its parameters | [`@model`](@ref), [`@parameters`](@ref) |
| Get the steady state | [`get_steady_state`](@ref) |
| Get the linear (or higher order) solution | [`get_solution`](@ref) |
| Impulse response functions | [`get_irf`](@ref), `plot_irf` |
| Simulate the model | [`simulate`](@ref), `plot_simulations` |
| Standard deviation, correlation, and other moments | [`get_moments`](@ref), [`get_standard_deviation`](@ref), [`get_correlation`](@ref), [`get_autocorrelation`](@ref) |
| Which shock drives which variable | [`get_variance_decomposition`](@ref), [`get_conditional_variance_decomposition`](@ref) |
| Forecast with given paths | [`get_conditional_forecast`](@ref), `plot_conditional_forecast` |
| Likelihood of data (for estimation) | [`get_loglikelihood`](@ref) |
| Unobserved variables and shocks behind the data | [`get_estimated_variables`](@ref), [`get_estimated_shocks`](@ref), [`get_shock_decomposition`](@ref), `plot_model_estimates` |
| Change equations of an existing model | [`update_equations!`](@ref), [`add_equation!`](@ref), [`remove_equation!`](@ref) |
| Read and write dynare files | [`translate_mod_file`](@ref), [`write_mod_file`](@ref) |

The `plot_*` functions require `import StatsPlots`.

```@autodocs
Modules = [
    MacroModelling,
    Base.get_extension(MacroModelling, :EnzymeExt),
    Base.get_extension(MacroModelling, :ForwardDiffExt),
    Base.get_extension(MacroModelling, :MooncakeExt),
    Base.get_extension(MacroModelling, :OptimExt),
    Base.get_extension(MacroModelling, :StatsPlotsExt),
    Base.get_extension(MacroModelling, :TuringExt),
]
Order   = [:function, :macro, :module]
Public  = true
Private = false
```
