import Mathlib.Algebra.Ring.Defs
import Mathlib.Tactic.Ring

namespace VerifiedVOLEPSI.CircuitPSISecretShareExtraction

/-- On an intersection item the receiver holds `payload - prfVal` and the
sender's unmasked OKVS output is `prfVal`, so the shares add to the payload. -/
theorem intersecting_item_reconstructs_exact_payload_across_shares
    {R : Type*} [CommRing R] {shareR shareS payload prfVal : R}
    (hshareR : shareR = payload - prfVal) (hshareS : shareS = prfVal) :
    shareR + shareS = payload := by
  rw [hshareR, hshareS]
  ring

/-- A single share is an additive mask of the payload: adding the PRF value
recovers the payload, and any two payloads can produce the same observed
share by choosing the mask as `payload - shareR`. -/
theorem individual_share_is_masked_by_prfVal
    {R : Type*} [CommRing R] (payload prfVal p1 p2 shareR : R) :
    let prf1 : R := p1 - shareR
    let prf2 : R := p2 - shareR
    (payload - prfVal) + prfVal = payload ∧
      (p1 - prf1 = shareR ∧ p2 - prf2 = shareR) := by
  intro prf1 prf2
  constructor
  · ring
  · constructor <;> ring

/-- Addition of complementary shares is commutative, so either party
reconstructs the same payload. -/
theorem share_order_does_not_change_reconstructed_payload
    {R : Type*} [CommRing R] {shareR shareS payload prfVal : R}
    (hshareR : shareR = payload - prfVal) (hshareS : shareS = prfVal) :
    shareS + shareR = payload := by
  rw [hshareR, hshareS]
  ring

end VerifiedVOLEPSI.CircuitPSISecretShareExtraction
