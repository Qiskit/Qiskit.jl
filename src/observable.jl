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

"""
    SparseObservable

Qiskit observable.  This is a wrapper of `QkObs`, which is similar to
`SparseObservable` in Python.
"""
mutable struct SparseObservable
    ptr::Ptr{QkObs}
    @doc"""
        SparseObservable(n::Integer)

    Construct an empty `SparseObservable` on `n` qubits.
    """
    function SparseObservable(n::Integer)
        n >= 0 || throw(ArgumentError("n must be non-negative."))
        obs = new(qk_obs_zero(n))
        finalizer(qk_obs_free, obs)
        obs
    end
end

function LibQiskit.qk_obs_free(obs::SparseObservable)::Nothing
    if obs.ptr != C_NULL
        qk_obs_free(obs.ptr)
        obs.ptr = C_NULL
    end
    nothing
end

Base.unsafe_convert(::Type{Ptr{QkObs}}, obs::SparseObservable) = _check_not_null(obs.ptr)

# Validate one term against an observable on `num_qubits` qubits, and return its
# bit terms and indices sorted by index.  `bit_terms` may hold `nothing` for an
# identity, so the String method can validate every position, identities
# included, as Python's `from_sparse_list` does, before dropping them.
function _sorted_term(
    num_qubits::Integer,
    bit_terms::AbstractVector,
    indices::AbstractVector{<:Integer},
)
    length(bit_terms) == length(indices) || throw(
        ArgumentError(
            "Got $(length(bit_terms)) bit terms but $(length(indices)) qubit indices.",
        ),
    )
    for i in indices
        1 <= i <= num_qubits || throw(
            ArgumentError(
                "Qubit index $i is out of range for a $num_qubits-qubit observable.",
            ),
        )
    end

    # The already-sorted case skips `sortperm` and its allocations.
    if !issorted(indices)
        perm = sortperm(indices)
        bit_terms = bit_terms[perm]
        indices = indices[perm]
    end
    
    # Once sorted, any duplicates sit next to each other.
    for (a, b) in zip(indices, Iterators.drop(indices, 1))
        a == b && throw(ArgumentError("Qubit index $a is duplicated."))
    end
    return bit_terms, indices
end

# Add a term that `_sorted_term` has already validated and sorted.
function _add_sorted_term!(
    obs::SparseObservable,
    bit_terms::AbstractVector{BitTerm.T},
    indices::AbstractVector{<:Integer},
    coeff::Number,
)::SparseObservable
    # C reads both arrays through raw pointers, so they must be contiguous
    # `Vector`s of the C types.  Each conversion makes one small copy.
    c_bit_terms = map(t -> reinterpret(QkBitTerm, t), bit_terms)
    c_indices = _c_indices(indices)
    c = ComplexF64(coeff)

    # `QkObsTerm` holds raw pointers into `c_bit_terms` and `c_indices`, which
    # the garbage collector cannot see, so keep both alive until C has read them.
    GC.@preserve c_bit_terms c_indices begin
        term = QkObsTerm(
            QkComplex64(real(c), imag(c)),
            length(c_indices),
            pointer(c_bit_terms),
            pointer(c_indices),
            qk_obs_num_qubits(obs),
        )
        qk_obs_add_term(obs, Ref(term))
    end
    return obs
end

"""
    add_term!(obs::SparseObservable, bit_terms::AbstractVector{BitTerm.T},
              indices::AbstractVector{<:Integer}, coeff::Number=1)::SparseObservable

Add the term `coeff * bit_terms[1] ⊗ bit_terms[2] ⊗ …` to `obs`, with
`bit_terms[i]` acting on qubit `indices[i]`, and return `obs`.

Qubit indices are 1-based and may be given in any order.  Each must be in
`1:num_qubits` and appear at most once; otherwise an `ArgumentError` is thrown
and `obs` is left unchanged.  Empty `bit_terms` and `indices` add an identity
term.

```julia
obs = SparseObservable(2)
add_term!(obs, [BitTerm.Z, BitTerm.Z], [1, 2], 0.5)
```
"""
function add_term!(
    obs::SparseObservable,
    bit_terms::AbstractVector{BitTerm.T},
    indices::AbstractVector{<:Integer},
    coeff::Number=1,
)::SparseObservable
    sorted_bit_terms, sorted_indices =
        _sorted_term(qk_obs_num_qubits(obs), bit_terms, indices)
    _add_sorted_term!(obs, sorted_bit_terms, sorted_indices, coeff)
end

"""
    add_term!(obs::SparseObservable, bit_terms::AbstractVector{QkBitTerm},
              indices::AbstractVector{<:Integer}, coeff::Number=1)::SparseObservable

Add a term given as `QkBitTerm` values from the C API.  The values are
reinterpreted as `BitTerm.T` without copying; otherwise this is the same as the
`BitTerm.T` method.

```julia
using Qiskit.LibQiskit: QkBitTerm_Z
add_term!(obs, [QkBitTerm_Z, QkBitTerm_Z], [1, 2], 0.5)
```
"""
add_term!(
    obs::SparseObservable,
    bit_terms::AbstractVector{QkBitTerm},
    indices::AbstractVector{<:Integer},
    coeff::Number=1,
)::SparseObservable = add_term!(obs, reinterpret(BitTerm.T, bit_terms), indices, coeff)

function Base.show(io::IO, obs::SparseObservable)
    if obs.ptr == C_NULL
        print(io, "SparseObservable(NULL)")
    else
        print(
            io,
            "SparseObservable($(qk_obs_num_qubits(obs)); $(qk_obs_num_terms(obs)) terms)",
        )
    end
end

function Base.show(io::IO, ::MIME"text/plain", obs::SparseObservable)
    if obs.ptr == C_NULL
        print(io, "SparseObservable(NULL)")
    else
        print(
            io,
            "SparseObservable with $(qk_obs_num_qubits(obs)) qubits\n  terms: $(qk_obs_num_terms(obs))",
        )
    end
end

export SparseObservable, add_term!
