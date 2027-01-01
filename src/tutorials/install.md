# Installation

This page explains how to install Julia and `MacroModelling.jl`, and how to check that everything works. No prior knowledge of Julia is necessary.

## Step 1: Install Julia

`MacroModelling.jl` requires [`julia`](https://julialang.org/install/) version 1.10 or higher. The recommended way to install Julia is `juliaup`, which also keeps Julia up to date.

- **Windows**: open the *Command Prompt* (or *PowerShell*) and run:

```powershell
winget install --name Julia --id 9NJNWW8PVKMN -e -s msstore
```

- **macOS and Linux**: open a *Terminal* and run:

```bash
curl -fsSL https://install.julialang.org | sh
```

Close the terminal window and open a new one. Type `julia` and press Enter. A prompt appears:

```
julia>
```

This is the Julia REPL, the command line of Julia. All code in this documentation can be entered here. Type `exit()` to leave Julia.

## Step 2: Install the packages

Enter the following in the Julia REPL. It installs `MacroModelling.jl` and `StatsPlots.jl`, which is necessary for plots:

```julia
using Pkg
Pkg.add(["MacroModelling", "StatsPlots"])
```

The installation is necessary only once. It downloads and compiles many packages and can take 10 minutes or more, depending on the computer.

Some pages of this documentation use additional packages. They are named at the start of the page and are installed in the same way, e.g. `Pkg.add("AxisKeys")`.

## Step 3: Check the installation

The following code defines a small model, sets the parameters, and plots how the economy reacts to a technology shock. Copy the entire block and paste it into the REPL:

```julia
using MacroModelling
import StatsPlots

@model RBC begin
    1 / c[0] = (β / c[1]) * (α * exp(z[1]) * k[0]^(α - 1) + (1 - δ))

    c[0] + k[0] = (1 - δ) * k[-1] + q[0]

    q[0] = exp(z[0]) * k[-1]^α

    z[0] = ρ * z[-1] + σ * ϵ[x]
end

@parameters RBC begin
    σ = 0.01
    ρ = 0.2
    δ = 0.02
    α = 0.5
    β = 0.95
end

plot_irf(RBC)
```

A window with four small charts opens. The first plot can take a minute or more, because Julia compiles the code when it is used for the first time. Later calls in the same session are fast. For this reason, keep the Julia session open while working with a model.

The tutorial [First model - simple RBC](@ref) explains each line of this code.

## How to use the code in this documentation

- **Code with the prompt `julia>`**: these blocks show the input and the output. Only the text after `julia>` is input. The REPL also accepts a pasted block that includes the `julia>` prompts, and ignores the output.
- **Order of the code blocks**: the blocks on a page build on each other. Run them from the top of the page to the bottom.
- **Greek letters and other symbols**: type the LaTeX name and press the Tab key, e.g. `\alpha` followed by Tab gives `α`, `\epsilon` followed by Tab gives `ϵ`, and `\^z` followed by Tab gives `ᶻ`. This works in the REPL and in VS Code. Names without special characters, such as `alpha`, work as well.
- **Help for a function**: type `?` in the REPL, followed by the name of the function, e.g. `?get_irf`. The [API](@ref) page contains the same information. The [Glossary](@ref) explains terms such as *non-stochastic steady state*.
- **Save a plot**: `StatsPlots.savefig("my_plot.png")` saves the last plot in the current folder. `pwd()` shows which folder this is.

## Work with files

For more than a few lines it is better to save the code in a file, e.g. `my_model.jl`, and to run the file from the REPL:

```julia
include("my_model.jl")
```

[`VS Code`](https://code.visualstudio.com/download) with the [`julia extension`](https://marketplace.visualstudio.com/items?itemName=julialang.language-julia) is a convenient editor for this purpose. It runs single lines (Shift + Enter) or the entire file, and shows the plots next to the code.

## Common problems

| Message or problem | Solution |
|:---|:---|
| `Package MacroModelling not found in current path` | The package is not installed in the active environment. Repeat step 2. |
| `@model` is not defined | The package is not loaded. Run `using MacroModelling` in each new Julia session. |
| `MethodError: no method matching plot_irf(...)` | The plot functions are available only after `import StatsPlots`. |
| `KeyedArray` is not defined | Install and load the package which provides it: `Pkg.add("AxisKeys")`, then `using AxisKeys`. |
| The model has no steady state solution | Check the equations and parameter values, and add bounds or a guess in [`@parameters`](@ref). See [Define the parameters](@ref rbc_define_parameters). |
| An old version is installed | Run `using Pkg; Pkg.update()`. `Pkg.status("MacroModelling")` shows the installed version. |

If a problem persists, open an [issue on GitHub](https://github.com/thorek1/MacroModelling.jl/issues). Include the code, the entire error message, and the output of `versioninfo()`.

## Next step

Continue with the tutorial [First model - simple RBC](@ref).
