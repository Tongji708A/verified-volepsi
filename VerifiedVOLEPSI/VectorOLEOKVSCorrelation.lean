import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.Ring

open scoped BigOperators

namespace VerifiedVOLEPSI.VectorOLEOKVSCorrelation

/-- One VOLE coordinate, after the receiver uploads the masked value `P - A`. -/
theorem vole_masked_coordinate_identity {R : Type*} [CommRing R]
    {B C A Δ P : R} (hvole : B = C + Δ * A) :
    B + Δ * (P - A) = C + Δ * P := by
  rw [hvole]; ring

/-- Linear OKVS decode: the dot product of a row with a value vector. -/
def okvsDecode {R : Type*} [CommRing R] {m : ℕ} (w v : Fin m → R) : R :=
  Finset.univ.sum (fun i => w i * v i)

/-- Pointwise VOLE masking is linear, so a row decodes the sender vector
as the `C` decode plus `Δ` times the decode of `P`. -/
theorem vole_okvs_sender_decode_split {R : Type*} [CommRing R] {m : ℕ}
    {B C A P row : Fin m → R} {Δ : R}
    (hvole : ∀ i, B i = C i + Δ * A i) :
    let D : Fin m → R := fun i => P i - A i
    let senderVec : Fin m → R := fun i => B i + Δ * D i
    okvsDecode row senderVec = okvsDecode row C + Δ * okvsDecode row P := by
  intro D senderVec
  unfold okvsDecode
  have hcoord : ∀ i, senderVec i = C i + Δ * P i := by
    intro i
    simpa [senderVec, D] using vole_masked_coordinate_identity (hvole i)
  simp_rw [hcoord, mul_add, Finset.sum_add_distrib]
  have hmul : ∀ i, row i * (Δ * P i) = Δ * (row i * P i) := fun i => by
    ring
  simp_rw [hmul]
  rw [← Finset.mul_sum]

/-- Sender's masked VOLE vector decodes to the receiver's OKVS value,
shifted by `Δ * target`, which cancels when the OKVS encodes `target`. -/
theorem vole_okvs_linear_decode_agreement {R : Type*} [CommRing R] {m : ℕ}
    {B C A P row : Fin m → R} {Δ target : R}
    (hvole : ∀ i, B i = C i + Δ * A i)
    (hokvs : okvsDecode row P = target) :
    let D : Fin m → R := fun i => P i - A i
    let senderVec : Fin m → R := fun i => B i + Δ * D i
    okvsDecode row senderVec - Δ * target = okvsDecode row C := by
  intro D senderVec
  have hsum := vole_okvs_sender_decode_split (B := B) (C := C) (A := A) (P := P)
    (row := row) (Δ := Δ) hvole
  rw [show okvsDecode row senderVec = okvsDecode row C + Δ * okvsDecode row P from hsum, hokvs]
  ring

end VerifiedVOLEPSI.VectorOLEOKVSCorrelation
