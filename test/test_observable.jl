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

obs = SparseObservable(5)
@test qk_obs_num_terms(obs) == 0
@test qk_obs_num_qubits(obs) == 5

@testset "BitTerm labels" begin
    @test Char(qk_bitterm_label(QkBitTerm_X)) == 'X'
    @test Char(qk_bitterm_label(QkBitTerm_Y)) == 'Y'
    @test Char(qk_bitterm_label(QkBitTerm_Z)) == 'Z'
    @test Char(qk_bitterm_label(QkBitTerm_Plus)) == '+'
    @test Char(qk_bitterm_label(QkBitTerm_Minus)) == '-'
    @test Char(qk_bitterm_label(QkBitTerm_Right)) == 'r'
    @test Char(qk_bitterm_label(QkBitTerm_Left)) == 'l'
    @test Char(qk_bitterm_label(QkBitTerm_Zero)) == '0'
    @test Char(qk_bitterm_label(QkBitTerm_One)) == '1'
end

@testset "BitTerm" begin
    pairs = [
        BitTerm.X => QkBitTerm_X,
        BitTerm.Y => QkBitTerm_Y,
        BitTerm.Z => QkBitTerm_Z,
        BitTerm.PLUS => QkBitTerm_Plus,
        BitTerm.MINUS => QkBitTerm_Minus,
        BitTerm.RIGHT => QkBitTerm_Right,
        BitTerm.LEFT => QkBitTerm_Left,
        BitTerm.ZERO => QkBitTerm_Zero,
        BitTerm.ONE => QkBitTerm_One,
    ]

    @test length(instances(BitTerm.T)) == length(pairs)
    for (t, qk) in pairs
        @test reinterpret(QkBitTerm, t) == qk
        @test reinterpret(BitTerm.T, qk) == t
        @test bit_label(t) == Char(qk_bitterm_label(qk))
    end

    @test sprint(show, BitTerm.PLUS) == "BitTerm.PLUS"
    @test repr("text/plain", BitTerm.PLUS) == "BitTerm.PLUS"
end

@testset "add_term! index validation" begin
    # Internal helper, tested directly so the validation rules are pinned down
    # independently of the C call.
    st = Qiskit._sorted_term

    # Already sorted: returned as given
    @test st(3, [BitTerm.X, BitTerm.Z], [1, 3]) == ([BitTerm.X, BitTerm.Z], [1, 3])

    # Unsorted: sorted by index, with the bit terms reordered to match
    @test st(3, [BitTerm.Z, BitTerm.X], [3, 1]) == ([BitTerm.X, BitTerm.Z], [1, 3])

    # Identities (`nothing`) are sorted like any other position
    @test st(3, [nothing, BitTerm.Z], [2, 1]) == ([BitTerm.Z, nothing], [1, 2])

    # Empty term is valid
    @test st(2, BitTerm.T[], Int[]) == (BitTerm.T[], Int[])

    # Length mismatch
    @test_throws ArgumentError st(2, [BitTerm.X], [1, 2])

    # Out of range, below and above
    @test_throws ArgumentError st(2, [BitTerm.X], [0])
    @test_throws ArgumentError st(2, [BitTerm.X], [3])

    # Duplicates, sorted and unsorted
    @test_throws ArgumentError st(2, [BitTerm.X, BitTerm.Z], [1, 1])
    @test_throws ArgumentError st(3, [BitTerm.X, BitTerm.Z, BitTerm.Y], [2, 1, 2])

    # An identity's index is still validated
    @test_throws ArgumentError st(2, [nothing, BitTerm.Z], [5, 1])
    @test_throws ArgumentError st(2, [nothing, BitTerm.Z], [1, 1])
end

@testset "add_term! with BitTerm values" begin
    obs = SparseObservable(3)

    # Returns `obs`, as `push!` will
    @test add_term!(obs, [BitTerm.Z, BitTerm.Z], [1, 2], 0.5) === obs
    @test qk_obs_num_terms(obs) == 1
    @test qk_obs_len(obs) == 2  # bit terms across all terms

    # Complex coefficient
    add_term!(obs, [BitTerm.X], [3], 0.25 + 0.5im)
    @test qk_obs_num_terms(obs) == 2
    @test qk_obs_len(obs) == 3

    # An empty term is a pure identity term
    add_term!(obs, BitTerm.T[], Int[], 2.0)
    @test qk_obs_num_terms(obs) == 3
    @test qk_obs_len(obs) == 3

    # Unsorted input builds the same observable as sorted input
    a = add_term!(SparseObservable(3), [BitTerm.Z, BitTerm.X], [3, 1], 0.5)
    b = add_term!(SparseObservable(3), [BitTerm.X, BitTerm.Z], [1, 3], 0.5)
    @test qk_obs_equal(a, b)
    # but not the same labels on swapped qubits
    c = add_term!(SparseObservable(3), [BitTerm.Z, BitTerm.X], [1, 3], 0.5)
    @test !qk_obs_equal(a, c)

    # The coefficient defaults to 1
    d = add_term!(SparseObservable(1), [BitTerm.Z], [1])
    e = add_term!(SparseObservable(1), [BitTerm.Z], [1], 1.0)
    @test qk_obs_equal(d, e)

    # Invalid input throws and leaves the observable unchanged
    obs2 = SparseObservable(2)
    @test_throws ArgumentError add_term!(obs2, [BitTerm.X], [3])
    @test_throws ArgumentError add_term!(obs2, [BitTerm.X, BitTerm.Z], [1, 1])
    @test qk_obs_num_terms(obs2) == 0
end

@testset "add_term! with QkBitTerm values" begin
    # Builds the same observable using QkBitTerm and BitTerm
    a = add_term!(SparseObservable(3), [QkBitTerm_Z, QkBitTerm_X], [3, 1], 0.5)
    b = add_term!(SparseObservable(3), [BitTerm.Z, BitTerm.X], [3, 1], 0.5)
    @test qk_obs_equal(a, b)

    # Returns `obs`; coefficient defaults to 1
    obs = SparseObservable(1)
    @test add_term!(obs, [QkBitTerm_Y], [1]) === obs
    @test qk_obs_num_terms(obs) == 1

    # Validation still applies
    @test_throws ArgumentError add_term!(SparseObservable(2), [QkBitTerm_X], [3])
end

@testset "add_term! with labels" begin
    # Builds the same observable using labels and BitTerm
    a = add_term!(SparseObservable(3), "ZX", [3, 1], 0.5)
    b = add_term!(SparseObservable(3), [BitTerm.Z, BitTerm.X], [3, 1], 0.5)
    @test qk_obs_equal(a, b)

    # Every label maps to the bit term with that label in the C API
    for t in instances(BitTerm.T)
        a = add_term!(SparseObservable(1), string(bit_label(t)), [1])
        b = add_term!(SparseObservable(1), [t], [1])
        @test qk_obs_equal(a, b)
    end

    # 'I' is accepted but not stored
    obs = SparseObservable(3)
    @test add_term!(obs, "XIZ", [1, 2, 3]) === obs
    @test qk_obs_len(obs) == 2
    @test qk_obs_equal(obs, add_term!(SparseObservable(3), "XZ", [1, 3]))

    # An all-identity label adds an identity term, like an empty one
    obs = add_term!(SparseObservable(2), "II", [1, 2], 2.0)
    @test qk_obs_num_terms(obs) == 1
    @test qk_obs_len(obs) == 0
    @test qk_obs_equal(obs, add_term!(SparseObservable(2), "", Int[], 2.0))

    # An identity's index is still validated, as in Python
    @test_throws ArgumentError add_term!(SparseObservable(2), "IZ", [5, 1])
    @test_throws ArgumentError add_term!(SparseObservable(2), "IZ", [1, 1])

    # Unknown characters (labels are case-sensitive) and length mismatch
    @test_throws ArgumentError add_term!(SparseObservable(2), "XQ", [1, 2])
    @test_throws ArgumentError add_term!(SparseObservable(1), "x", [1])
    @test_throws ArgumentError add_term!(SparseObservable(1), "L", [1])
    @test_throws ArgumentError add_term!(SparseObservable(2), "XZ", [1])
end

@testset "Base.show" begin
    obs = SparseObservable(3)

    # Compact form
    io = IOBuffer()
    show(io, obs)
    @test String(take!(io)) == "SparseObservable(3; 0 terms)"

    # text/plain form for REPL display
    io = IOBuffer()
    show(io, MIME"text/plain"(), obs)
    output = String(take!(io))
    @test startswith(output, "SparseObservable with 3 qubits")
    @test contains(output, "terms: 0")

    # NULL path
    obs5 = SparseObservable(5)
    finalize(obs5)
    io = IOBuffer()
    show(io, obs5)
    @test String(take!(io)) == "SparseObservable(NULL)"
    show(io, MIME"text/plain"(), obs5)
    @test String(take!(io)) == "SparseObservable(NULL)"
end
