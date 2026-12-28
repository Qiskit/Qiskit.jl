```@meta
CurrentModule = Qiskit
```

# Qiskit.jl

Documentation for [Qiskit.jl](https://github.com/Qiskit/Qiskit.jl).

The documentation of [Qiskit's C API](https://quantum.cloud.ibm.com/docs/en/api/qiskit-c) may also be useful to reference when using this library.

## Building circuits

Operations are added to a [`QuantumCircuit`](@ref) using the `!`-suffixed
functions in [`Qiskit.Operations`](@ref), which take the circuit as their first
argument:

```julia
using Qiskit.Operations

qc = QuantumCircuit(2, 2)
h!(qc, 1)
cx!(qc, 1, 2)
measure!(qc, 1, 1)
measure!(qc, 2, 2)
```

The `Operations` names are not exported from `Qiskit` itself — you opt in with
`using Qiskit.Operations` — so generic verbs such as `measure!` and `reset!`
only enter your namespace if you ask for them. They can also be referenced
fully-qualified, e.g. `Qiskit.h!`.

Indexing of qubits and clbits starts at one rather than zero, following Julia
convention.

Each operation is also available in a property-style form that mirrors Qiskit's
Python API:

```julia
qc = QuantumCircuit(2, 2)
qc.h(1)
qc.cx(1, 2)
qc.measure(1, 1)
qc.measure(2, 2)
```

`h!(qc, 1)` and `qc.h(1)` append the same instruction. Following Julia
convention, the `!` function returns `qc`, whereas the property-style form
returns `nothing`.

## Reading observable terms

Use [`SparseObservable`](@ref) and [`add_term!`](@ref) to construct an
observable, then index it to retrieve a [`SparseTerm`](@ref):

```julia
using Qiskit

obs = SparseObservable(3)
add_term!(obs, "XZ", [1, 3], 0.5)
add_term!(obs, "Y", [2], 0.25)

length(obs)          # 2 (number of terms)
term = obs[1]
term.coeff           # 0.5 + 0.0im
term.bit_terms       # [BitTerm.X, BitTerm.Z]
term.indices         # [1, 3]
term.num_qubits      # 3
bit_labels(term)     # "XZ"

obs[end]             # the final term
for term in obs
    println(term)
end
```

Term indices and qubit indices are both 1-based. The characters returned by
[`bit_labels`](@ref) correspond to the qubits in `term.indices`; identities
on omitted qubits are implicit. An identity term has empty bit terms and
indices but still contributes one term to `length(obs)`.

Each retrieved term is an independent snapshot: adding more terms to the
observable or modifying the retrieved term's arrays does not change the
other object.

## Using the C API directly

Parts of the C API without a Julia wrapper yet can be called through
[`Qiskit.LibQiskit`](@ref).  Its functions mirror C except in error handling:
a failing exit code throws an exception, and an `error` out-parameter is
dropped because its message goes into that exception.  Indices are 0-based, as
in C.  The wrapper types can be passed in place of C pointers.

```julia
using Qiskit
using Qiskit.LibQiskit

qc = QuantumCircuit(3)

# There is no Julia wrapper for this gate yet.
qk_circuit_gate(qc, QkGate_XXPlusYY, UInt32[0, 1], [0.3, 0.0])
qc.data[1].qubits  # [1, 2], since the Julia wrappers are 1-based

# Integers come back as their C types.
Int(qk_circuit_num_qubits(qc))  # 3

# A failing exit code becomes an exception.
qk_circuit_unitary(qc, ComplexF64[1 1; 1 1], UInt32[0], 1, true)  # throws

# A pointer returned by C is the caller's to free, or to hand to a wrapper type.
qc2 = QuantumCircuit(qk_circuit_copy(qc))
```

```@docs
Qiskit.LibQiskit
```

## API Reference

```@index
```

```@autodocs
Modules = [Qiskit, Qiskit.Operations, Qiskit.BitTerm]
```
