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

export SparseObservable
