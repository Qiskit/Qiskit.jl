# This code is part of Qiskit.
#
# (C) Copyright IBM 2025.
#
# This code is licensed under the Apache License, Version 2.0. You may
# obtain a copy of this license in the LICENSE.txt file in the root directory
# of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
#
# Any modifications or derivative works of this code must retain this
# copyright notice, and modified files need to carry a notice indicating
# that they have been altered from the originals.

@testset "Parameter" begin
    value(p) = as_real(p)  # numeric value of an expression built only from numbers

    @testset "Construction" begin
        p = Parameter("theta")
        @test string(p) == "theta"
        @test isa(p, Parameter)
        @test ismissing(as_real(p))

        p2 = Parameter(3.14)
        @test as_real(p2) ≈ 3.14

        p3 = Parameter(2.5 + 1.0im)
        @test isa(p3, Parameter)

        p4 = Parameter(42)
        @test as_real(p4) ≈ 42.0
    end

    @testset "Copy and equality" begin
        a = Parameter("a")
        b = copy(a)
        @test a == b

        c = Parameter("c")
        @test a != c
    end

    @testset "Hash" begin
        a = Parameter("a")
        c = Parameter("c")

        # Equal parameters hash equally, so they work as `Dict` keys and in a `Set`.
        @test hash(a) == hash(copy(a))
        d = Dict(a => 1, c => 2)
        @test d[copy(a)] == 1
        @test d[copy(c)] == 2
        @test length(Set([a, copy(a), c])) == 2

        s = a + c
        @test hash(s) == hash(copy(s))
        @test Dict(s => :sum)[copy(s)] == :sum

        # Numeric parameters hash by value.
        @test hash(Parameter(1)) == hash(Parameter(1.0))
        @test hash(Parameter(0.0)) == hash(Parameter(-0.0))
        @test length(Set([Parameter(2.5), Parameter(2.5), Parameter(3.5)])) == 2
    end

    @testset "Arithmetic" begin
        a = Parameter("a")
        b = Parameter("b")

        # Symbolic results: check that the right operator and operands appear,
        # and that the operations are distinguishable and reproducible.
        for (op, sym) in ((+, "+"), (-, "-"), (*, "*"), (/, "/"))
            s = string(op(a, b))
            @test occursin("a", s) && occursin("b", s) && occursin(sym, s)
            @test op(a, b) == op(copy(a), copy(b))
        end
        s = string(a^b)
        @test occursin("a", s) && occursin("b", s)
        @test occursin("^", s) || occursin("**", s)
        @test a^b == copy(a)^copy(b)

        @test (a + b) != (a - b)
        @test (a * b) != (a / b)

        s = string(-a)
        @test occursin("a", s) && occursin("-", s)
        @test -a == -copy(a)
        @test -a != a

        # Built entirely from numbers, the same operations give numbers.
        x = Parameter(6.0)
        y = Parameter(2.0)
        @test value(x + y) == 8.0
        @test value(x - y) == 4.0
        @test value(x * y) == 12.0
        @test value(x / y) == 3.0
        @test value(x^y) == 36.0
        @test value(-x) == -6.0
    end

    @testset "Arithmetic with reals" begin
        a = Parameter("a")
        exprs = (a + 2.0, 2.0 + a, a - 1.5, 1.5 - a, a * 3.0, 3.0 * a, a / 2.0, 2.0 / a)
        for expr in (exprs..., a^2, 2^a)
            @test isa(expr, Parameter)
            @test occursin("a", string(expr))
            @test ismissing(as_real(expr))
        end
        s = string(a + 2.0)
        @test occursin("+", s) && occursin("2", s)
        s = string(a * 3.0)
        @test occursin("*", s) && occursin("3", s)

        # With a numeric parameter the value is known.
        x = Parameter(6.0)
        @test value(x + 2.0) == 8.0
        @test value(2.0 + x) == 8.0
        @test value(x - 1.5) == 4.5
        @test value(1.5 - x) == -4.5
        @test value(x * 3.0) == 18.0
        @test value(3.0 * x) == 18.0
        @test value(x / 2.0) == 3.0
        @test value(2.0 / x) ≈ 1 / 3
        @test value(x^2) == 36.0
        @test value(2^x) == 64.0
    end

    @testset "Unary functions" begin
        a = Parameter("a")
        for f in (sin, cos, tan, asin, acos, atan, log, exp, abs, sign, conj)
            expr = f(a)
            @test isa(expr, Parameter)
            @test ismissing(as_real(expr))
            @test expr == f(copy(a))
        end
        @test occursin("sin", string(sin(a)))
        @test occursin("cos", string(cos(a)))
        @test sin(a) != cos(a)

        @test value(sin(Parameter(π / 2))) ≈ 1.0
        @test isapprox(value(cos(Parameter(π / 2))), 0.0; atol=1e-12)
        @test value(tan(Parameter(π / 4))) ≈ 1.0
        @test value(asin(Parameter(1.0))) ≈ π / 2
        @test isapprox(value(acos(Parameter(1.0))), 0.0; atol=1e-12)
        @test value(atan(Parameter(1.0))) ≈ π / 4
        @test value(log(Parameter(ℯ))) ≈ 1.0
        @test value(exp(Parameter(0.0))) == 1.0
        @test value(abs(Parameter(-3.0))) == 3.0
        @test value(sign(Parameter(-3.0))) == -1.0
        @test conj(Parameter(2.5)) isa Parameter
    end

    @testset "Numeric evaluation" begin
        p = Parameter(2.5)
        @test as_real(p) ≈ 2.5

        p2 = Parameter(1.0 + 2.0im)
        @test as_real(p2) ≈ 1.0

        # `missing` (not `NaN`) for unbound parameters, as `get_instruction` does.
        a = Parameter("a")
        @test ismissing(as_real(a))
        @test ismissing(as_real(a + 1))
        @test ismissing(as_real(Parameter(2) * a))

        # Expressions of numbers evaluate, nested or not.
        @test as_real(Parameter(2) * Parameter(3) + 1) == 7.0
        @test as_real(Parameter(2)^3 - Parameter(1) / 4) == 7.75
    end

    @testset "Show" begin
        p = Parameter("theta")
        io = IOBuffer()
        show(io, p)
        @test String(take!(io)) == "Parameter(theta)"

        p2 = Parameter(3.14)
        io = IOBuffer()
        show(io, p2)
        @test String(take!(io)) == "Parameter(3.14)"

        finalize(p2)
        show(io, p2)
        @test String(take!(io)) == "Parameter(NULL)"
    end

    @testset "Parameterized circuit gates" begin
        qc = QuantumCircuit(2, 0)
        theta = Parameter("theta")

        qc.rz(theta, 1)
        @test qc.num_instructions == 1
        @test qc.data[1].name == "rz"
        # An unbound parameter is read back as a `Parameter`, not a number.
        @test qc.data[1].params[1] isa Parameter
        @test qc.data[1].params[1] == theta
        @test string(qc.data[1].params[1]) == "theta"

        qc.rx(theta, 2)
        @test qc.num_instructions == 2
        @test qc.data[2].name == "rx"
        @test qc.data[2].params[1] == theta

        qc_copy = copy(qc)
        @test qc_copy.num_instructions == 2
        @test qc_copy.data[1].params[1] == theta
    end

    @testset "Parameterized !-suffixed functions" begin
        qc = QuantumCircuit(2, 0)
        theta = Parameter("theta")

        rz!(qc, theta, 1)
        @test qc.num_instructions == 1
        @test qc.data[1].name == "rz"
        @test qc.data[1].params[1] == theta
    end

    @testset "Expression as gate parameter" begin
        qc = QuantumCircuit(2, 0)
        theta = Parameter("theta")
        expr = 2 * theta + 1.0

        qc.rz(expr, 1)
        @test qc.num_instructions == 1
        @test qc.data[1].name == "rz"
        @test qc.data[1].params[1] isa Parameter
        @test qc.data[1].params[1] == expr
        @test string(qc.data[1].params[1]) == string(expr)
    end

    @testset "Mixed real and Parameter arguments" begin
        qc = QuantumCircuit(1, 0)
        theta = Parameter("theta")

        # The real values are wrapped in `Parameter`s instead of throwing.
        qc.u(theta, 0.5, 0.25, 1)
        inst = qc.data[1]
        @test inst.name == "u"
        @test inst.params isa Vector{Union{Float64,Parameter,Missing}}
        @test inst.params[1] == theta
        @test inst.params[2] == 0.5
        @test inst.params[3] == 0.25

        qc.u(0.1, theta, 0.3, 1)
        inst = qc.data[2]
        @test inst.params[1] == 0.1
        @test inst.params[2] == theta
        @test inst.params[3] == 0.3

        # Integers count as reals too.
        qc.u(theta, 1, 2, 1)
        @test qc.data[3].params[2] == 1.0
        @test qc.data[3].params[3] == 2.0

        # Anything else is still rejected, and the circuit is unchanged.
        @test_throws ArgumentError qc.u(theta, "x", 0.25, 1)
        @test_throws ArgumentError qc.u(theta, 1.0 + 2.0im, 0.25, 1)
        @test qc.num_instructions == 3
    end

    @testset "Bound expressions read back as numbers" begin
        qc = QuantumCircuit(1, 0)
        qc.rz(Parameter(2) * Parameter(3), 1)
        @test qc.data[1].params == [6.0]
        @test qc.data[1].params isa Vector{Union{Float64,Parameter,Missing}}
    end
end
