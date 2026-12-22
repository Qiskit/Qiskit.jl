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
