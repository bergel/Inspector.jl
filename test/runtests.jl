using Inspector: Inspector, navigations, i, navigation_structural, views
using Test
using Statistics

@testset "Basic" begin
    @testset "Number" begin
        io = IOBuffer()
        i(4.0; io)
        output = String(take!(io))
        @test contains(output, "Typeof: Float64\nValue: 4.0\n")
        @test isempty(navigation_structural(4.0))
        @test length(navigations(4.0)) == 1
        @test views(4.0) |> length == 1
    end

    @testset "Vector of numbers" begin
        io = IOBuffer()
        i([1,2,3]; io)
        output = String(take!(io))
        @test contains(output, "Typeof: Vector{Int64}\nValue: [1, 2, 3]\n") ||
              contains(output, "Typeof: Vector{Int32}\nValue: [1, 2, 3]\n")
        @test navigations([1,2,3]) |> length == 1
        @test navigation_structural([1,2,3]) |> length == 3

        @test views([1,2,3]) |> length == 1

        function print_statistics(o::Vector, io=stdout,)
            printstyled(io, "Length: $(length(o))\n", color=:magenta)
            printstyled(io, "Sum: $(sum(o))\n", color=:magenta)
            printstyled(io, "Avg: $(mean(o))\n", color=:magenta)
        end
        function Inspector.views(obj::Vector)
            if !(eltype(obj) <: Number)
                return [Inspector.view_basic]
            end
            return [
                Inspector.view_basic,
                (o, io=stdout)->begin
                    print_statistics(o, io)
                end]
        end

        @test views([1,2,3]) |> length == 2
        @test views(4.0) |> length == 1
    end
end
