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

"""
    BitTerm

The single-qubit terms of a [`SparseObservable`](@ref Qiskit.SparseObservable), like Python's
`SparseObservable.BitTerm`.  The values are `BitTerm.X`, `BitTerm.Y`,
`BitTerm.Z`, `BitTerm.PLUS`, `BitTerm.MINUS`, `BitTerm.RIGHT`,
`BitTerm.LEFT`, `BitTerm.ZERO` and `BitTerm.ONE`, and their type is
`BitTerm.T`.

Each value has the same bits as the matching `QkBitTerm` from the C API, so
converting between them with `reinterpret` costs nothing.
Use [`bit_label`](@ref Qiskit.bit_label) for a value's one-character label.
"""
module BitTerm

# The values must match `QkBitTerm` in the C API; the tests check each one.
@enum T::UInt8 begin
    Z = 0x01
    X = 0x02
    Y = 0x03
    ONE = 0x05
    MINUS = 0x06
    LEFT = 0x07
    ZERO = 0x09
    PLUS = 0x0a
    RIGHT = 0x0b
end

# Idiomatic prints, instead of the default `Z::T = 0x01`
Base.show(io::IO, t::T) = print(io, "BitTerm.", Symbol(t))
Base.show(io::IO, ::MIME"text/plain", t::T) = show(io, t)

end # module BitTerm

"""
    bit_label(t::BitTerm.T)::Char

Return the one-character label of a single-qubit term, as used in Qiskit, for
example `'X'` for `BitTerm.X` or `'+'` for `BitTerm.PLUS`.
"""
bit_label(t::BitTerm.T)::Char = Char(qk_bitterm_label(reinterpret(QkBitTerm, t)))

export BitTerm, bit_label
