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
end
