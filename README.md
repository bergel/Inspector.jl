# Inspector

[![Build Status](https://github.com/bergel/Inspector.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/bergel/Inspector.jl/actions/workflows/CI.yml?query=branch%3Amain)

## Examples

```Julia
i(4)
```

```Julia
i([1, 2, 4, 1, -1])
```


```Julia
struct MyPoint
    x
    y
end

function Inspector.views(p::MyPoint)
    return [Inspector.view_basic]
end


```