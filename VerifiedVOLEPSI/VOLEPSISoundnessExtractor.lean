import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Ring

namespace VerifiedVOLEPSI.VOLEPSISoundnessExtractor

/-- Reusing one VOLE mask coordinate `A` on two session OKVS encodings
cancels `A` and yields the raw encoding difference. -/
theorem reusing_vole_mask_A_across_two_sessions_exposes_okvs_difference
    {R : Type*} [CommRing R] (P1 P2 A : R) :
    let D1 := P1 - A
    let D2 := P2 - A
    D1 - D2 = P1 - P2 := by
  intro D1 D2
  ring

/-- Omitting the VOLE mask (`A = 0`) leaves the OKVS encoding in the clear. -/
theorem zero_vole_mask_exposes_raw_okvs_directly {R : Type*} [CommRing R] (P : R) :
    P - (0 : R) = P :=
  sub_zero P

/-- Zero masks on both sessions still cancel, so the upload difference is the raw OKVS difference. -/
theorem zero_masks_on_both_sessions_expose_raw_okvs_difference
    {R : Type*} [CommRing R] (P1 P2 : R) :
    (P1 - (0 : R)) - (P2 - (0 : R)) = P1 - P2 := by
  ring

end VerifiedVOLEPSI.VOLEPSISoundnessExtractor
