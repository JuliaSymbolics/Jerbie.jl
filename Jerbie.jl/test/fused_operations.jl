@testset "Symbolic fma and muladd" begin
    # The benchmark fixture includes Jerbie directly, where overwrites can succeed.
    @test parentmodule(which(fma, Tuple{Num, Num, Num})) === Symbolics

    @variables x
    vars = Dict("x" => x)
    for op in (fma, muladd)
        for (args, operands, expected) in (
                ((x, 2, 3), "x 2 3", 11.0),
                ((2, x, 3), "2 x 3", 11.0),
                ((2, 3, x), "2 3 x", 10.0),
                ((x, x, 3), "x x 3", 19.0),
                ((x, 2, x), "x 2 x", 12.0),
                ((2, x, x), "2 x x", 12.0),
                ((x, x, x), "x x x", 20.0),
            )
            sexpr = "($(nameof(op)) $operands)"
            expr = Jerbie.from_sexpr(sexpr, vars)
            @test isequal(op(args...), expr)
            @test Jerbie.to_sexpr(expr) == sexpr
            @test Jerbie.fast_eval(expr, [x])(4.0) == expected
        end

        raw = Symbolics.unwrap(x)
        @test isequal(op(raw, 2, 3), Symbolics.unwrap(op(x, 2, 3)))
        @test isequal(op(x, raw, 3), op(x, x, 3))
        constant_sexpr = "($(nameof(op)) (/ 3 2) 2 3)"
        constant_expr = Jerbie.from_sexpr(constant_sexpr, vars)
        @test Jerbie.to_sexpr(constant_expr) == constant_sexpr
        @test Jerbie.fast_eval(constant_expr, Num[])() == 6.0
    end
end
