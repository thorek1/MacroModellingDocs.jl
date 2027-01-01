# Glossary

This page explains the terms used in this documentation in plain language. The examples refer to the model in the tutorial [First model - simple RBC](@ref).

## Economic and statistical terms

| Term | Meaning |
|:---|:---|
| **DSGE model** | *Dynamic stochastic general equilibrium* model: a set of equations which describe how households, firms, and policy makers interact over time, while random events (shocks) hit the economy. |
| **RBC model** | *Real business cycle* model: a simple DSGE model in which changes in technology cause the business cycle. |
| **Endogenous variable** | A variable whose value is determined by the model, e.g. consumption `c`. |
| **Shock (exogenous variable)** | A random event from outside the model, e.g. the technology shock `ϵᶻ`. In the model equations shocks are marked with `[x]`. Shocks have a standard deviation of one. The size of their effect is set with a parameter, e.g. `σᶻ`. |
| **Parameter** | A constant in the equations, e.g. the discount factor `β`. |
| **State variable** | A variable whose value of the previous period matters for the present, e.g. the capital stock `k`. |
| **Timing `[0]`, `[1]`, `[-1]`** | Value of a variable in the present, next, and previous period. |
| **Non-stochastic steady state (NSSS, also SS)** | The values at which all variables stay constant if there are no shocks. The package calculates it from the equations and the parameters. |
| **Stochastic steady state (SSS)** | The values at which the variables settle if no shocks occur, but agents take into account that shocks are possible. It differs from the NSSS only for higher order solutions. |
| **Impulse response function (IRF)** | The path of the variables after a single shock, compared to a situation without the shock. |
| **Generalised IRF (GIRF)** | The average effect of a shock over many simulations with random shocks. Relevant for nonlinear solutions, where the effect of a shock depends on the state of the economy. |
| **Perturbation solution** | An approximation of the solution of the model around the steady state. *First order* is linear and fast. *Second* and *third order* are nonlinear, more precise further away from the steady state, and take the effects of risk into account. |
| **Pruning** | A method which keeps simulations of higher order solutions from exploding. |
| **Policy function** | The part of the solution which shows how the variables of today depend on the state variables and shocks. |
| **Calibration** | Setting parameter values such that the model matches certain targets. |
| **Calibration equation** | An equation in the [`@parameters`](@ref) block that finds a parameter value for a steady state target, e.g. `δ \| k[ss] / q[ss] = 10` (find `δ` such that the ratio of capital to output is 10). |
| **Moments** | Statistics such as the mean, the standard deviation, or the correlation of variables. |
| **Variance decomposition (also FEVD)** | The share of the variation of a variable which is due to each shock. |
| **Shock decomposition** | The contribution of each shock to the path of a variable in the data. |
| **Conditional forecast** | A forecast in which the path of some variables or shocks is given. |
| **Occasionally binding constraint (OBC)** | A constraint which matters only in some periods, e.g. an interest rate which cannot fall below zero. |
| **Effective lower bound (ELB, also ZLB)** | The lowest interest rate which the central bank can set. The most common example of an OBC. |
| **Observables** | The variables of the model for which data is available. |
| **Loglikelihood** | A number which measures how well the model with certain parameter values explains the data. Higher is better. |
| **Filter** | A method to infer the shocks and unobserved variables from the data, and to calculate the loglikelihood, e.g. the Kalman filter. |
| **Smoother** | A filter which uses the entire data sample for the estimate of each period, instead of only the data up to that period. |
| **Prior and posterior** | The assumptions about the parameters before (prior) and after (posterior) looking at the data. |
| **NUTS** | *No-U-Turn Sampler*: an algorithm which draws parameter values from the posterior. The draws form a *chain*. |
| **Automatic differentiation (AD)** | A method to calculate exact derivatives of a program. Fast estimation and calibration algorithms need these derivatives. |

## Julia terms

| Term | Meaning |
|:---|:---|
| **REPL** | The command line of Julia, with the prompt `julia>`. |
| **Package** | An extension of Julia. Install it once with `Pkg.add("Name")` and load it in each session with `using Name` or `import Name`. |
| **Macro** | A command with an `@`, e.g. `@model`. It turns the code after it into other code. |
| **`Symbol`** | A name with a colon in front, e.g. `:c`. The package uses symbols to refer to variables, shocks, and parameters. |
| **`Pair`** | Two values joined by `=>`, e.g. `:α => 0.3` (set parameter `α` to 0.3). |
| **`Tuple`, `Vector`, `Matrix`** | Lists of values: `(1, 2)` is a `Tuple`, `[1, 2]` is a `Vector`, and `[1 2; 3 4]` is a `Matrix` with two rows and two columns. |
| **`KeyedArray`** | A table with labelled rows and columns, provided by the `AxisKeys` package. Access an entry by its labels with round brackets, e.g. `irf(:c, 1, :ϵᶻ)`, or by its position with square brackets, e.g. `irf[1, 1, 1]`. |
| **Keyword argument** | An optional input of a function, given by name after the other inputs, e.g. `periods = 20` in `plot_irf(RBC, periods = 20)`. |
| **Function with `!`** | Such a function changes something that exists already. For example, `plot_irf!` adds lines to the last plot. |
