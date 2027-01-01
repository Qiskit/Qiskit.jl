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

@testset "Transpiler" begin
    @testset "transpile_bv" begin
        # Julia translation of qiskit-sdk/test/c/test_transpiler.c
        num_qubits = 10
        target = Qiskit.Target(num_qubits)

        x_entry = Qiskit.target_entry_gate(QkGate_X)
        for i in 1:num_qubits
            error = 0.8e-6 * i
            duration = 1.8e-9 * i
            Qiskit.add_property!(x_entry, [i], duration, error)
        end
        Qiskit.add_instruction!(target, x_entry)

        sx_entry = Qiskit.target_entry_gate(QkGate_SX)
        for i in 1:num_qubits
            error = 0.8e-6 * i
            duration = 1.8e-9 * i
            Qiskit.add_property!(sx_entry, [i], duration, error)
        end
        Qiskit.add_instruction!(target, sx_entry)

        rz_entry = Qiskit.target_entry_gate(QkGate_RZ)
        for i in 1:num_qubits
            error = 0.0
            duration = 0.0
            Qiskit.add_property!(rz_entry, [i], duration, error)
        end
        Qiskit.add_instruction!(target, rz_entry)

        ecr_entry = Qiskit.target_entry_gate(QkGate_ECR)
        for i in 1:(num_qubits-1)
            inst_error = 0.0090393 * (num_qubits - i + 1)
            inst_duration = 0.020039
            Qiskit.add_property!(ecr_entry, [i, i + 1], inst_duration, inst_error)
        end
        Qiskit.add_instruction!(target, ecr_entry)

        qc = QuantumCircuit(num_qubits)
        qc.x(10)
        for i in 1:num_qubits
            qc.h(i)
        end
        for i in 1:2:(num_qubits-1)
            qc.cx(i, num_qubits)
        end
        options = TranspileOptions()
        options.seed = 42
        transpile_result = transpile(qc, target, options)
        io = IOBuffer()
        show(io, transpile_result)
        @test contains(String(take!(io)), "TranspileResult")

        finalize(transpile_result.layout)
        io = IOBuffer()
        show(io, transpile_result.layout)
        @test String(take!(io)) == "TranspileLayout(NULL)"

        op_counts = transpile_result.circuit.count_ops()
        @test Set(keys(op_counts)) == Set(["sx", "ecr", "x", "rz"])
        for inst in transpile_result.circuit.data
            if inst.name == "ecr"
                @test inst.num_qubits == 2
                @test inst.qubits[1] ∈ 1:num_qubits
                @test inst.qubits[2] ∈ 1:num_qubits
                @test inst.qubits[1] + 1 == inst.qubits[2]
            end
        end
    end

    @testset "Base.show for TranspileResult and TranspileLayout" begin
        target = Qiskit.Target(2)
        h_entry = Qiskit.target_entry_gate(QkGate_H)
        Qiskit.add_property!(h_entry, [1], 0.0, 0.0)
        Qiskit.add_property!(h_entry, [2], 0.0, 0.0)
        Qiskit.add_instruction!(target, h_entry)

        qc = QuantumCircuit(2)
        qc.h(1)
        result = transpile(qc, target)

        # Compact show (used when nested inside another object's display)
        io = IOBuffer()
        show(io, result)
        output = String(take!(io))
        @test startswith(output, "TranspileResult(")
        @test contains(output, "QuantumCircuit(")
        @test contains(output, "TranspileLayout(")

        # text/plain form for REPL display
        io = IOBuffer()
        show(io, MIME"text/plain"(), result)
        output = String(take!(io))
        @test startswith(output, "TranspileResult:")
        @test contains(output, "circuit:")
        @test contains(output, "layout:")

        # TranspileLayout NULL path (after ownership is transferred)
        finalize(result.layout)
        io = IOBuffer()
        show(io, result.layout)
        @test String(take!(io)) == "TranspileLayout(NULL)"
    end

    @testset "A result that cannot be adopted frees what it owns" begin
        target = Qiskit.Target(1)
        qc = QuantumCircuit(1)
        raw = Ref(QkTranspileResult(C_NULL, C_NULL))
        qk_transpile(qc, target, C_NULL, raw)

        # Without a circuit, the layout has no owner, so adopting frees it.
        freed = Ptr{QkTranspileLayout}[]
        free_layout(ptr) = (push!(freed, ptr); qk_transpile_layout_free(ptr))
        @test_throws "Ptr{QkCircuit} is NULL." Qiskit._adopt(
            QkTranspileResult(C_NULL, raw[].layout);
            free_layout,
        )
        @test freed == [raw[].layout]
        # Without a layout, the circuit is already wrapped, so the GC frees it.
        @test_throws "Ptr{QkTranspileLayout} is NULL." Qiskit._adopt(
            QkTranspileResult(raw[].circuit, C_NULL),
        )
    end

    @testset "Transpiler errors report the description from Qiskit" begin
        # The target has fewer qubits than the circuit needs, so the transpiler
        # fails and writes a description of why into its error-string argument.
        qc = QuantumCircuit(5)
        qc.h(1)
        target = Qiskit.Target(2)
        err = try
            transpile(qc, target)
            nothing
        catch e
            e
        end
        @test err isa ErrorException
        @test contains(err.msg, "Insufficient qubits in target")

        # An exit code with no accompanying description still gets our own summary.
        @test_throws "Index out of bounds." Qiskit.LibQiskit.check_exit_code(
            QkExitCode_IndexError,
        )
    end

    @testset "TranspileOptions" begin
        options = TranspileOptions()
        @test options.optimization_level == 2
        @test options.seed == -1
        @test options.approximation_degree == 1.0

        # Keyword constructor overrides only the given properties
        seeded = TranspileOptions(seed=42)
        @test seeded.seed == 42
        @test seeded.optimization_level == 2
        @test seeded.approximation_degree == 1.0
        seeded = TranspileOptions(optimization_level=1, approximation_degree=NaN)
        @test seeded.optimization_level == 1
        @test seeded.seed == -1
        @test isnan(seeded.approximation_degree)
        @test_throws ArgumentError TranspileOptions(optimization_level=5)
        @test_throws ArgumentError TranspileOptions(seed=true)

        options.optimization_level = 3
        options.seed = 42
        options.approximation_degree = 0.5
        @test options.optimization_level == 3
        @test options.seed == 42
        @test options.approximation_degree == 0.5

        @test issetequal(
            propertynames(options),
            (:optimization_level, :seed, :approximation_degree),
        )

        @test_throws ArgumentError options.optimization_level = 5
        @test_throws ArgumentError options.optimization_level = -1
        @test_throws ArgumentError options.approximation_degree = 1.5
        @test_throws ArgumentError options.optimization_level = "foo"
        @test_throws ArgumentError options.optimization_level = true
        @test_throws ArgumentError options.seed = true
        @test_throws ArgumentError options.unknown_property = 1
        # The internal struct can be read but not replaced, so validation can't be bypassed
        @test options.options isa Qiskit.LibQiskit.QkTranspileOptions
        @test_throws ArgumentError options.options =
            Qiskit.LibQiskit.QkTranspileOptions(UInt8(99), Int64(7), 5.0)
        @test options.optimization_level == 3

        io = IOBuffer()
        show(io, options)
        output = String(take!(io))
        @test startswith(output, "TranspileOptions(optimization_level = 3, seed = ")
        # The compact form is valid constructor syntax, so it round-trips
        roundtripped = eval(Meta.parse(output))
        @test roundtripped.optimization_level == options.optimization_level
        @test roundtripped.seed == options.seed
        @test isequal(roundtripped.approximation_degree, options.approximation_degree)

        io = IOBuffer()
        show(io, MIME"text/plain"(), options)
        output = String(take!(io))
        @test startswith(output, "TranspileOptions:")
        @test contains(output, "optimization_level:")
        @test contains(output, "seed:")
        @test contains(output, "approximation_degree:")

        # Options can be passed to transpile as a positional argument
        target = Qiskit.Target(2)
        h_entry = Qiskit.target_entry_gate(QkGate_H)
        Qiskit.add_property!(h_entry, [1], 0.0, 0.0)
        Qiskit.add_property!(h_entry, [2], 0.0, 0.0)
        Qiskit.add_instruction!(target, h_entry)

        qc = QuantumCircuit(2)
        qc.h(1)
        result = transpile(qc, target, options)
        @test result.circuit isa QuantumCircuit
    end
end
