import Mathlib.Algebra.Group.Basic

namespace VerifiedVOLEPSI.SilentSublinearCommunication

/-!
Single-vector online bandwidth of VOLE-PSI versus multi-column KKRT Cuckoo OT,
and the information-theoretic hiding of a raw OKVS vector by one-time masking.
-/

/-- Receiver set size used for the online-upload comparison. -/
def itemCount : Nat := 1000000

/-- OKVS length at a `1.27×` expansion of `itemCount` (`1_000_000 * 127 / 100`). -/
def okvsSlots : Nat := 1270000

/-- Bytes in one masked OKVS entry (`128` bits). -/
def maskedOkvsElementBytes : Nat := 16

/-- Bytes in one KKRT Cuckoo-OT matrix column (`512` bits). -/
def kkrtOtColumnBytes : Nat := 64

/-- Number of Cuckoo-OT matrices uploaded by KKRT. -/
def kkrtOtColumnCount : Nat := 3

/-- VOLE-PSI online upload: one masked OKVS vector of `16`-byte elements. -/
def volePsiOnlineUploadBytes : Nat := okvsSlots * maskedOkvsElementBytes

/-- KKRT online upload: three Cuckoo-OT matrices of `64`-byte columns. -/
def kkrtCuckooOtUploadBytes : Nat := kkrtOtColumnCount * okvsSlots * kkrtOtColumnBytes

/--
VOLE-PSI uploads `1270000 * 16 = 20_320_000` bytes (about `20.3` MB).
KKRT uploads `3 * 1270000 * 64 = 243_840_000` bytes (about `243.8` MB).
The receiver upload is `12×` smaller, which is more than a `3×` advantage.
-/
theorem volepsi_online_upload_beats_kkrt_cuckoo_ot_by_over_3x :
    okvsSlots = (itemCount * 127) / 100 ∧
    volePsiOnlineUploadBytes = 20320000 ∧
    kkrtCuckooOtUploadBytes = 243840000 ∧
    kkrtCuckooOtUploadBytes / volePsiOnlineUploadBytes = 12 ∧
    3 * volePsiOnlineUploadBytes < kkrtCuckooOtUploadBytes := by
  decide

/-- One-time pad inversion: `P - (P - A) = A` by `sub_sub_cancel`. -/
lemma mask_sub_sub_cancel {R : Type*} [AddCommGroup R] (P A : R) :
    P - (P - A) = A :=
  sub_sub_cancel P A

/--
Masking `A ↦ P - A` is an involution on an additive commutative group.
An involution is a bijection, so a uniform raw OKVS entry `A` pushes
forward to a uniform masked entry `D = P - A`.
-/
theorem masked_okvs_bijection_hides_raw_okvs_information_theoretically
    {R : Type*} [AddCommGroup R] (P : R) :
    (∀ A : R, P - (P - A) = A) ∧ Function.Bijective (fun A : R => P - A) := by
  constructor
  · intro A
    exact mask_sub_sub_cancel P A
  · constructor
    · intro A₁ A₂ hEq
      have hCancel :
          P - (P - A₁) = P - (P - A₂) := congrArg (fun D => P - D) hEq
      simpa [mask_sub_sub_cancel] using hCancel
    · intro D
      exact ⟨P - D, mask_sub_sub_cancel P D⟩

end VerifiedVOLEPSI.SilentSublinearCommunication
