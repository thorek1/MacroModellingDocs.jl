# Parameters That Change Over Time

Some parameters are not constant over a sample or a simulation. Examples are a new inflation target, a change in the volatility of shocks, or a tax reform. The period in which a parameter takes a new value is a break point. `MacroModelling.jl` solves the model for the parameters of each regime and connects the regimes: the state variables carry over their level at the break point.

This guide will demonstrate how to define break points and how to use them in impulse response functions, simulations, model estimates, conditional forecasts, and the likelihood. The estimation of a model with a break point is shown in the [estimation tutorial](../tutorials/estimation.md#Parameters-that-change-over-time).

Agents do not anticipate break points. They take the parameter values of the current period as permanent, and the change is a surprise.

## Define the model

The examples use a simple real business cycle model:

```@setup howto_break_points
ENV["GKSwstype"] = "100"
using Random
Random.seed!(30)
```

```@repl howto_break_points
using MacroModelling
import StatsPlots
@model RBC begin
    1  /  c[0] = (β  /  c[1]) * (α * exp(z[1]) * k[0]^(α - 1) + (1 - δ))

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
```

## Define break points

Break points are part of the `parameters` argument. The simplest input is a `Dict` from the period to the new parameter values. Here, `β` is 0.96 from period 5 onwards, and from period 30 onwards `β` is 0.95 again and the standard deviation of the shock is 0.02:

```@repl howto_break_points
break_points = Dict(5 => :β => 0.96, 30 => (:β => 0.95, :std_z => 0.02))
```

The same break points can be written as a `KeyedArray` (provided by the `AxisKeys` package) with one row per parameter and one column per period. Entries which are `nothing`, `missing`, or `NaN` leave the parameter unchanged:

```@repl howto_break_points
using AxisKeys
break_points_ka = KeyedArray([0.96    0.95
                              nothing 0.02],
                              Parameters = [:β, :std_z],
                              Periods = [5, 30])
```

The parameters defined previously apply before the first break point. A value for period `0` replaces them for the call. The parameter values of the model are the same before and after a call with break points.

## Impulse response functions and simulations

With `shocks = :none` the output shows only the transition between the steady states:

```@repl howto_break_points
plot_irf(RBC, parameters = Dict(5 => :β => 0.96), shocks = :none)
```

![RBC transition after a break point](../assets/break_point_transition__RBC__no_shock__1.png)

In period 5 households become more patient. Consumption drops in this period, because households save more, and capital increases slowly. Consumption then converges to its new and higher steady state. The black line shows the steady state of the parameters in the respective period, and the right axis shows the deviation from the steady state before the first break point.

The function `get_irf` returns the same information. The output has `periods` periods after the last break point:

```@repl howto_break_points
get_irf(RBC, parameters = break_points, shocks = :none, levels = true, periods = 10)
```

Shocks and break points can be combined. The following call simulates the model with random shocks and both break points:

```@repl howto_break_points
Random.seed!(3)
sim_data = simulate(RBC, parameters = break_points)([:q],:,:simulate)
```

Break points work with all solution algorithms, with generalised impulse response functions, and with [occasionally binding constraints](obc.md). More examples are in the section on [break points of IRFs](../plot_irf.md#Break-points).

## Model estimates and shock decomposition

The estimates of variables and shocks accept the same break points. The periods count the columns of the data:

```@repl howto_break_points
get_estimated_shocks(RBC, sim_data, parameters = break_points)
```

The estimated shocks have a similar volatility before and after period 30, because the break point of `std_z` captures the change. Without this break point, the estimated shocks would be twice as volatile from period 30 onwards.

```@repl howto_break_points
plot_model_estimates(RBC, sim_data, parameters = break_points)
```

![RBC model estimates with break points](../assets/estimates_break_points__RBC__1.png)

The shock decomposition has one more component: `Break points`. This is the path of the variables without shocks. The black line shows the steady state in each period, and the bars start on this line. The `Break points` bar is thus the distance between the path without shocks and the steady state of the period. The values of `get_shock_decomposition` are all relative to the steady state before the first break point.

If the periods of the data have dates as labels, the break points can be dates. The new values apply from the first period of the data at or after the date:

```@repl howto_break_points
using Dates
quarters = Date(2000, 1, 1) .+ Month.(3 .* (0:size(sim_data, 2) - 1))
dated_data = KeyedArray(collect(sim_data), Variables = [:q], Quarters = quarters)
get_shock_decomposition(RBC, dated_data, parameters = Dict(Date(2001, 1, 1) => :β => 0.96,
                                                          Date(2007, 4, 1) => (:β => 0.95, :std_z => 0.02)))
```

### Counterfactuals with a given path of shocks

The functions for estimates and plots also take a [path of shocks](../plot_model_estimates.md#Filter-free-shock-paths) instead of a filter, for example from filter-free estimation. No filter is used in this case: the model is simulated along the shocks, and the parameters change at the break points. One use is a counterfactual. Here, the shocks estimated with the break points are applied to the model without them:

```@repl howto_break_points
estimated_shocks = get_estimated_shocks(RBC, sim_data, parameters = break_points);

plot_model_estimates(RBC, sim_data, parameters = break_points)

plot_model_estimates!(RBC, sim_data, estimated_shocks)
```

![RBC estimates with break points and counterfactual without them](../assets/estimates_break_points_counterfactual__RBC__1.png)

The two paths are the same before period 5. The difference afterwards is the effect of the break points, given these shocks. Where the steady states of the runs in a comparison differ because of break points, each run has its steady state as a dash-dotted line in its colour. With `parameters = break_points` in the second call the plot would reproduce the estimates of the first one.

## Conditional forecasts

Conditional forecasts accept break points in the same way. Here, output is 0.05 above its steady state in the first two periods, and `β` changes in period 5:

```@repl howto_break_points
conditions = KeyedArray([0.05 0.05], Variables = [:q], Periods = 1:2)
plot_conditional_forecast(RBC, conditions, parameters = Dict(5 => :β => 0.96), conditions_in_levels = false)
```

![RBC conditional forecast with a break point](../assets/cnd_fcst_break_points__RBC__1.png)

With `conditions_in_levels = false` the conditions are deviations from the steady state of the parameters in the respective period.

## Likelihood

The likelihood takes the parameter values as a `Matrix` with one column per regime, and the keyword `break_points` with the first period of each new regime. The parameters must be in the same order as in `get_parameters(RBC)`:

```@repl howto_break_points
get_parameters(RBC)
regime_1 = copy(RBC.parameter_values)
regime_2 = copy(regime_1)
regime_2[get_parameters(RBC) .== "β"] .= 0.96
regime_3 = copy(regime_1)
regime_3[get_parameters(RBC) .== "std_z"] .= 0.02
get_loglikelihood(RBC, sim_data, hcat(regime_1, regime_2, regime_3), break_points = [5, 30])
```

The data was simulated with these break points. The likelihood with constant parameters is lower:

```@repl howto_break_points
get_loglikelihood(RBC, sim_data, regime_1)
```

The model starts in the steady state of the first regime. A different `initial_state` goes after the matrix, as in the likelihood without break points. It contains the levels of all variables. For example, capital starts 1 % above its steady state here:

```@repl howto_break_points
initial_state = collect(get_irf(RBC, shocks = :none, variables = :all, periods = 1, levels = true)[:, 1, 1])
initial_state[get_variables(RBC) .== "k"] .*= 1.01
get_loglikelihood(RBC, sim_data, hcat(regime_1, regime_2, regime_3), initial_state, break_points = [5, 30])
```

Instead of levels, `initial_state` can contain deviations from the steady state of the first regime, as a vector of vectors. With pruning there is one vector for each component of the state, otherwise one vector.

The section on [break points of the filters](../filters.md#Break-points) describes how the filters treat a break point. The likelihood is differentiable with respect to all entries of the matrix and to `initial_state`, except for the particle filters.

## Supported functions

| Input | Functions |
|---|---|
| `parameters` with break points | `get_irf`, `simulate`, `get_girf`, `get_conditional_forecast`, `get_estimated_variables`, `get_estimated_shocks`, `get_estimated_variable_standard_deviations`, `get_model_estimates`, `get_shock_decomposition` |
| `parameters` with break points | `plot_irf`, `plot_simulation`, `plot_girf`, `plot_conditional_forecast`, `plot_model_estimates`, `plot_shock_decomposition`, and the versions which add to a plot (e.g. `plot_irf!`) |
| `parameters` with break points and a path of shocks | `get_estimated_variables`, `get_estimated_shocks`, `get_model_estimates`, `get_shock_decomposition`, `plot_model_estimates`, `plot_shock_decomposition` |
| `Matrix` of parameter values and `break_points` | `get_loglikelihood` for all filters, and for given shocks (filter-free) |

Functions which describe the model at one set of parameters (e.g. `get_steady_state`, `get_solution`, or `get_moments`) do not accept break points. Call them once for the parameters of each regime.
