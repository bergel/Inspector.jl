# Inspector

[![Run tests](https://github.com/bergel/Inspector.jl/actions/workflows/run_tests.yml/badge.svg)](https://github.com/bergel/Inspector.jl/actions/workflows/run_tests.yml)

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
