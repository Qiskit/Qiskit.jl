# This code is part of Qiskit.
#
# (C) Copyright IBM 2026.
#
# This code is licensed under the Apache License, Version 2.0. You may
# obtain a copy of this license in the LICENSE.txt file in the root directory
# of this source tree or at http://www.apache.org/licenses/LICENSE-2.0.
#
# Any modifications or derivative works of this code must retain this
# copyright notice, and modified files need to carry a notice indicating
# that they have been altered from the originals.


@testset "LibQiskit" begin
    @testset "Functions that do not return an exit code are LibQiskitUnchecked's" begin
        @test qk_circuit_num_qubits === Qiskit.LibQiskitUnchecked.qk_circuit_num_qubits
        @test qk_circuit_new === Qiskit.LibQiskitUnchecked.qk_circuit_new
        @test QkGate_H === Qiskit.LibQiskitUnchecked.QkGate_H
    end

    @testset "The generated export list is complete" begin
        unchecked = Set(names(Qiskit.LibQiskitUnchecked))
        delete!(unchecked, :LibQiskitUnchecked)
        delete!(unchecked, :Qiskit_jll)
        @test issubset(unchecked, Set(names(LibQiskit)))
    end

    @testset "A failing exit code throws" begin
        qc = QuantumCircuit(1, 0)
        @test qk_circuit_unitary !== Qiskit.LibQiskitUnchecked.qk_circuit_unitary
        non_unitary = ComplexF64[1 1; 1 1]
        @test_throws "Matrix is not unitary." qk_circuit_unitary(
            qc,
            non_unitary,
            UInt32[0],
            1,
            true,
        )
        @test qk_circuit_reset(qc, 0) === nothing
        @test qc.num_instructions == 1
    end

    @testset "Every exit code has a message from the C header" begin
        for code in instances(QkExitCode)
            code == QkExitCode_Success && continue
            err = try
                check_exit_code(code)
            catch e
                e
            end
            @test err isa ErrorException && !startswith(err.msg, "Unrecognized")
        end
        @test_throws "Unrecognized error code from Qiskit: 9999" check_exit_code(
            QkExitCode(9999),
        )
    end

    @testset "The error out-parameter is dropped and its message is thrown" begin
        qc = QuantumCircuit(3, 0)
        target = Qiskit.Target(1)
        result = Ref(QkTranspileResult(C_NULL, C_NULL))
        @test_throws "Insufficient qubits in target" qk_transpile(
            qc,
            target,
            C_NULL,
            result,
        )
    end

    @testset "Wrapper types convert to pointers" begin
        qc = QuantumCircuit(3, 2)
        @test qk_circuit_num_qubits(qc) == 3
        finalize(qc)
        @test_throws "Ptr{QkCircuit} is NULL." qk_circuit_num_qubits(qc)
    end

    @testset "Functions that take ownership clear the wrapper" begin
        qc = QuantumCircuit(1)
        for (obj, free) in (
            (QuantumCircuit(1), qk_circuit_free),
            (DAGCircuit(qc), qk_dag_free),
            (SparseObservable(1), qk_obs_free),
            (Parameter("x"), qk_param_free),
            (Qiskit.Target(1), qk_target_free),
            (Qiskit.target_entry_gate(QkGate_H), qk_target_entry_free),
            (transpile(qc, Qiskit.Target(1)).layout, qk_transpile_layout_free),
        )
            free(obj)
            @test obj.ptr == C_NULL
            # A second free, and the finalizer, are then no-ops.
            free(obj)
            @test obj.ptr == C_NULL
        end

        target = Qiskit.Target(1)
        entry = Qiskit.target_entry_gate(QkGate_H)
        qk_target_add_instruction(target, entry)
        @test entry.ptr == C_NULL
        @test target.num_instructions == 1
        @test_throws "Ptr{QkTargetEntry} is NULL." qk_target_add_instruction(target, entry)

        state = Ref{Ptr{QkTranspilerStageState}}(C_NULL)
        qk_transpile_state_new(state)
        @test qk_transpile_state_layout(state[]) == C_NULL
        layout = transpile(QuantumCircuit(1), target).layout
        qk_transpile_state_layout_set(state[], layout)
        @test layout.ptr == C_NULL
        @test qk_transpile_layout_num_output_qubits(qk_transpile_state_layout(state[])) == 1
        @test_throws "Ptr{QkTranspileLayout} is NULL." qk_transpile_state_layout_set(
            state[],
            layout,
        )
        qk_transpile_state_free(state[])
    end
end
