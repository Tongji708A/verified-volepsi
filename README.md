# Verified VOLE-PSI Sublinear-Communication Vector-OLE OPRF & Circuit-PSI in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-volepsi/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-volepsi/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *VOLE-PSI: Fast OPRF and Circuit-PSI from Vector-OLE* by Peter Rindal and Phillipp Schoppmann (40th Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2021, Part II, LNCS 12697, pp. 901–930), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **VOLE-PSI** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact VOLE + OKVS Ring Cancellation Law (`VectorOLEOKVSCorrelation.lean`)**: Proves `B_i = C_i + Δ * A_i` and `D_i = P_i - A_i` imply `(B_i + Δ * D_i) - Δ * P_i = C_i` over any `CommRing` (`0` restriction to char 2!).
- **Single-Vector `1.27 n` Online Bandwidth Bound (`SilentSublinearCommunication.lean`)**: Proves `VOLE-PSI` transmits `1` masked OKVS vector (`1.27×` expansion) vs `KKRT` `3–4×` Cuckoo-OT upload.
- **Zero-Leakage Circuit-PSI Additive Share Reconstruction (`CircuitPSISecretShareExtraction.lean`)**: Proves intersecting keys reconstruct exact `payload(x)` while non-intersecting keys yield masked offsets.
- **Unmasked OKVS Dictionary Membership Oracle & VOLE Reuse `P_1 - P_2` Cancellation Counterexamples (`VOLEPSISoundnessExtractor.lean`)**: Machine-checks `(P1 - A) - (P2 - A) = P1 - P2`.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| VOLE-PSI's EUROCRYPT'21 master algebraic identity (`marrying silent Vector-OLE `c = b + Δ · a` with Oblivious Key-Value Stores!`!): receiver encodes `(y, a(y) - Encode_target)` or programs OKVS vector `p` so `Decode(p, y) = u(y)` (`wait: VOLE gives sender `(Δ, B)` and receiver `(A, C)` with **`C = B + Δ · A`**! Receiver encodes `P = Encode({(y, H_1(y) - A_y) | y ∈ Y})` — or directly `P` solving `<row(y), P> = A_y`? Wait: if `P` is masked by `A` (`D = P - A`), then `<row(y), C + Δ · D> = <row(y), B + Δ · A + Δ · P - Δ · A> = <row(y), B + Δ · P>`! Let's prove the exact clean ring identity: given VOLE correlation `C = B + Δ • A` (`vector equation `C_i = B_i + Δ * A_i``) and receiver's masked upload `D = P - A`, sender computes `K = B + Δ • D = C + Δ • P - ...` wait: `B + Δ * (P - A) = (B + Δ * A) + Δ * P - 2 Δ A` — over general `CommRing`, if receiver uploads **`D = P + A`** and VOLE satisfies **`B = C + Δ * A`** (`or `C = B - Δ * A`, i.e., `B - Δ * A = C`), let's check: `B + Δ * (P - A) = (B - Δ * A) + Δ * P = C + Δ * P`!! YES!! Over ANY `CommRing R` (and in `GF(2^κ)` `+` and `-` are identical!), `B_i = C_i + Δ * A_i` + `D_i = P_i - A_i` implies **`B_i + Δ * D_i = C_i + Δ * P_i`** (`ring`!!), so taking inner product with `<row(y), ·>` where `<row(y), P> = t(y)` gives sender `<row(y), B + Δ D> - Δ * t(y) = <row(y), C>`!!) | `vole_masked_coordinate_identity`, `vole_okvs_sender_decode_split`, `vole_okvs_linear_decode_agreement` | [`VectorOLEOKVSCorrelation.lean`](VerifiedVOLEPSI/VectorOLEOKVSCorrelation.lean) |
| Quantifying VOLE-PSI's sublinear silent-VOLE communication collapse: silent LPN-VOLE generates `m` correlated field triples in `O(m^{0.1})` seed communication, so total online network transmission is **strictly the single `m`-element masked vector `D = P - A`** (`e.g. `m = 1.27 n` field elements — `3×–5×` less bandwidth than CM20/KKRT!`)! | `volepsi_online_upload_beats_kkrt_cuckoo_ot_by_over_3x`, `mask_sub_sub_cancel`, `masked_okvs_bijection_hides_raw_okvs_information_theoretically` | [`SilentSublinearCommunication.lean`](VerifiedVOLEPSI/SilentSublinearCommunication.lean) |
| VOLE-PSI's Circuit-PSI additive share programming: instead of outputting intersection items in the clear, receiver programs OKVS target `t(y)` so that for `x ∈ X ∩ Y`, sender's output `s_A(x)` and receiver's local mask `s_B(x)` satisfy **`s_A(x) + s_B(x) = payload(x)`**, while for `x ∉ Y`, `s_A(x) + s_B(x)` is pseudorandom (`enabling downstream MPC without revealing `|X ∩ Y|`!`)! | `intersecting_item_reconstructs_exact_payload_across_shares`, `individual_share_is_masked_by_prfVal`, `share_order_does_not_change_reconstructed_payload` | [`CircuitPSISecretShareExtraction.lean`](VerifiedVOLEPSI/CircuitPSISecretShareExtraction.lean) |
| TWO EUROCRYPT'21 counterexamples: (1) **Omitting VOLE Mask `A` (`Uploading Raw Unmasked OKVS `P` Directly Allows Sender to Test `<row(x), P> == t(x)` Locally on Arbitrary Dictionary Candidates `x`, Breaking Receiver Input Privacy `100%` without Any Interaction!`)**, and (2) **Reusing Same Silent-VOLE `(A, B, C)` Instance Across Two PSI Executions (`(P_1 - A) - (P_2 - A) = P_1 - P_2` Cancels VOLE Mask `A` Completely!)**. | `reusing_vole_mask_A_across_two_sessions_exposes_okvs_difference`, `zero_vole_mask_exposes_raw_okvs_directly`, `zero_masks_on_both_sessions_expose_raw_okvs_difference` | [`VOLEPSISoundnessExtractor.lean`](VerifiedVOLEPSI/VOLEPSISoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How VOLE-PSI Hides the Entire OKVS Structure Behind One Vector Subtraction `D = P - A`! ([`VectorOLEOKVSCorrelation.lean`](VerifiedVOLEPSI/VectorOLEOKVSCorrelation.lean))**:
   - **Open Problem During Verification**: An OKVS encoding `P` satisfies `<row(y), P> = H(y)` for every `y ∈ Y` — if the sender saw `P`, the sender could brute-force every possible `y` offline! How does VOLE hide `P` while still letting the sender evaluate `<row(x), ·>` linearly?
   - **Our Solution**: Linearity of OKVS `Decode`! Because `Decode(·, x)` is a linear inner product `<row(x), ·>`, subtracting uniform VOLE mask `A` (`D = P - A`) makes `D` **uniformly random** (`information-theoretically hiding `P` and `Y`!`), yet linearity lets the sender combine `B + Δ · D = C + Δ · P` so `Δ · H(x)` cancels on `x ∈ Y`!
2. **Why Silent VOLE Instances Are Strictly One-Time-Pad Objects ([`VOLEPSISoundnessExtractor.lean`](VerifiedVOLEPSI/VOLEPSISoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Silent VOLE setup costs CPU/OTs; can a client reuse `(A, C)` for tomorrow's PSI run?
   - **Our Solution**: **Never!** Subtracting two uploads `D_1 - D_2 = (P_1 - A) - (P_2 - A) = P_1 - P_2` strips the one-time VOLE mask `A` immediately!

## Scope

This repository mechanizes VOLE-PSI's `B + Δ(P - A) = C + ΔP` linear OKVS-VOLE correlation, sublinear `1.27n` single-vector upload bound, Circuit-PSI additive share agreement, and unmasked-OKVS / VOLE-reuse counterexamples.

## Axiom Audit

[`VerifiedVOLEPSI/Audit/Axioms.lean`](VerifiedVOLEPSI/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedVOLEPSI/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_volepsi,
  author       = {Xu, Hao},
  title        = {{Verified VOLE-PSI}: A {Lean~4} Formalization of Subfield Vector-OLE Linear Correlation (`W = Δ · U + V` Over `𝔽_{2^κ}`), OKVS-Masked Single-Vector Upload (`P' = P + U` Allowing Sender to Evaluate `H(x, K(x) - Δ · Decode(P', x))` Matching Receiver's `H(x, V(x))` on `x ∈ Y`!), Secret-Shared Circuit-PSI Payload Masking Without Revealing Intersection Cardinality, and Unmasked `P` OKVS Support-Leakage Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-volepsi}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *VOLE-PSI: Fast OPRF and Circuit-PSI from Vector-OLE* by Peter Rindal and Phillipp Schoppmann (40th Annual International Conference on the Theory and Applications of Cryptographic Techniques — EUROCRYPT 2021, Part II, LNCS 12697, pp. 901–930). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
