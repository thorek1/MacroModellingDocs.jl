# Solution Errors

The `plot_solution_error` function shows how far a perturbation solution is from solving the equations of the model. It is the counterpart of [`plot_solution`](@ref): the chosen state is on the x-axis, but each subplot shows the error of one equation instead of one variable.

A perturbation solution is exact only close to the non-stochastic steady state. The error tells how far from it the solution can be trusted, and whether a higher order is worth it.

## What the error is

For each value of the chosen state the present variables follow from the solution, with all other states in the relevant steady state and no shocks in the present period. The variables of the next period follow from the solution as well, for each of the possible shocks of the next period. The residual of an equation is the expectation of what is left of it (written as an expression that is equal to 0), computed by numerical integration over these shocks.

A residual is in the units of its equation, so residuals of different equations cannot be compared. By default (`dimensionless = true`) the plots therefore show the dimensionless error of Judd (1992): the relative change of one variable of the present period with which the equation holds, with the variables of the next period unchanged. For the Euler equation

```math
\frac{1}{c_t} = E_t\left[\frac{\beta}{c_{t+1}} R_{t+1}\right]
```

and consumption this is ``|c^{*}_t / c_t - 1|``, where ``c^{*}_t = 1 / E_t[\beta R_{t+1} / c_{t+1}]`` is the consumption with which the equation holds. An error of 0.01 says that consumption is off by 1 %.

Each equation uses the variable of the present period with the largest effect on it at the steady state. The y-axis names the variable. For variables that are 0 in the steady state (and for the auxiliary variables of occasionally binding constraints) the change is in levels, e.g. ``|\Delta x|``.

The plots show the logarithm to base 10 of the absolute error: -2 is an error of 1 %, -4 one of 0.01 %. A sharp dip marks a state where the error changes its sign. A dot shows the error of each solution at its relevant steady state. Where the solution is exact there, the line goes down to 1e-12 and the dot is at this value.

To see the residuals in the units of the equations use `dimensionless = false`:

```julia
plot_solution_error(Gali_2015_chapter_3_nonlinear, :A, dimensionless = false)
```

## Basic Usage

The examples use the model defined in [Policy Functions](@ref):

```julia
plot_solution_error(Gali_2015_chapter_3_nonlinear, :A)
```

![Gali 2015 solution error](assets/solution_error__Gali_2015_chapter_3_nonlinear__A__1.png)

The first three subplots summarise the errors at each value of the state: the largest, the mean and the median over the equations that have a subplot of their own. The other subplots show one equation each, with its number and text in the title. Equations that the solution solves exactly (errors below 1e-12 at all values of the state) are not shown and do not count in the mean and the median.

## Compare solutions with `plot_solution_error!`

`plot_solution_error!` adds the errors of another solution to the plot. As with `plot_solution!`, any input can differ: the solution algorithm, parameters, the model, and so on.

```julia
plot_solution_error(Gali_2015_chapter_3_nonlinear, :A)

plot_solution_error!(Gali_2015_chapter_3_nonlinear, :A,
    algorithm = :second_order)

plot_solution_error!(Gali_2015_chapter_3_nonlinear, :A,
    algorithm = :pruned_third_order)
```

![Gali 2015 solution error - compare orders](assets/solution_error_orders__Gali_2015_chapter_3_nonlinear__A__1.png)

## Approximation error and risk

The total error has two parts. The approximation error is the error without risk: there are no shocks in the next period and the solution is used without its risk terms. The error due to risk is the rest. `error_type` selects what the plot shows: `:total` (default), `:approximation`, or `:risk`. Each call gives one line, and `plot_solution_error!` combines them:

```julia
plot_solution_error(Gali_2015_chapter_3_nonlinear, :A)

plot_solution_error!(Gali_2015_chapter_3_nonlinear, :A,
    error_type = :approximation)

plot_solution_error!(Gali_2015_chapter_3_nonlinear, :A,
    error_type = :risk)
```

![Gali 2015 solution error - total, approximation and risk](assets/solution_error_types__Gali_2015_chapter_3_nonlinear__A__1.png)

The parts have a sign and add up to the total. The plots show absolute values, so the lines do not add up: parts with opposite signs can partly cancel in the total.

At first order the approximation error is zero at the steady state and grows with the distance from it. The error due to risk is present also at the steady state, in equations with expectations. This is why the smallest total error is not always at the steady state. At second and third order the error due to risk also includes the errors of the risk terms of the solution, which occur in equations without expectations as well.

For second and third order solutions the parts are not available with occasionally binding constraints enforced.

## Arguments

`equations` selects the equations. Numbers are the positions in the output of [`get_dynamic_equations`](@ref). A variable or shock selects the equations that contain it, with a time index only those with this timing:

```julia
# equations with a variable of the next period in inflation
plot_solution_error(Gali_2015_chapter_3_nonlinear, :A, equations = "Pi[1]")

# the second equation of the model
plot_solution_error(Gali_2015_chapter_3_nonlinear, :A, equations = 2)
```

`σ` sets the range of the state in standard deviations (default: 2), as in `plot_solution`.

`quadrature_nodes` sets the number of Gauss-Hermite nodes per shock for the expectation over the shocks of the next period. The number of evaluations grows with the power of the number of shocks. With the default `:auto` it is at most 729 for up to 6 shocks, and for more shocks (`n`) a rule with `2n² + 1` nodes is used, which is exact for polynomials of degree 5.

The remaining arguments (algorithm, parameters, plot attributes, saving) work as in [Policy Functions](@ref).

## Occasionally binding constraints

If the model has occasionally binding constraints and `ignore_obc = false`, they are enforced with the piecewise perturbation solution (see [How the constraints are enforced](@ref)). The errors then contain the risk that a constraint binds in the next period, which the piecewise solution does not take into account. With `ignore_obc = true` the errors are those of the equations with the constraints, under a solution that ignores them.
