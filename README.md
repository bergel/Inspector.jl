# Inspector

[![Run tests](https://github.com/bergel/Inspector.jl/actions/workflows/run_tests.yml/badge.svg)](https://github.com/bergel/Inspector.jl/actions/workflows/run_tests.yml)

## Examples

The inspector can be open on any object:
```Julia
using Inspector

i(4)
```

Consider this second example:

```Julia
i([1, 2, 4, 1, -1])
```

It displays the following:

```Julia
julia> i([1, 2, 4, 1, -1])
====================
Typeof: Vector{Int64}
Value: [1, 2, 4, 1, -1]

Jumping to...
 > [1] -> 1
   [2] -> 2
   [3] -> 4
   [4] -> 1
   [5] -> -1
```

We can define new views, for example:

```Julia
using Statistics

function print_statistics(o::Vector, io=stdout,)
    printstyled(io, "Length: $(length(o))\n", color=:magenta)
    printstyled(io, "Sum: $(sum(o))\n", color=:magenta)
    printstyled(io, "Avg: $(mean(o))\n", color=:magenta)
end
function Inspector.views(obj::Vector{T}) where T <: Number
    return [Inspector.view_basic, print_statistics]
end
```

The code above extends the method `Inspector.views`

We can open the inspector on a collection:

```Julia
i([1, 2, 4, 1, -1])
```

Which shows:

```Julia
julia> i([1, 2, 4, 1, -1])
====================
Typeof: Vector{Int64}
Value: [1, 2, 4, 1, -1]

Length: 5
Sum: 7
Avg: 1.4

Jumping to...
 > [1] -> 1
   [2] -> 2
   [3] -> 4
   [4] -> 1
   [5] -> -1
```

Additional information is shown in magenta.

Views can be complex. Consider
```Julia
]add UnicodePlots
```

```Julia
using UnicodePlots
function print_lineplot(obj::Vector{T}, io) where T <: Number
    lineplot(obj)
end
function Inspector.views(obj::Vector{T}) where T <: Number
    return [Inspector.view_basic, print_statistics, (o, _) -> show(print_lineplot(o))]
end
```

<img width="867" height="721" alt="Screenshot 2025-10-15 at 20 27 44" src="https://github.com/user-attachments/assets/78dce5b0-ec5a-4d49-911d-68e3521d4882" />
