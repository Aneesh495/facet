{-# OPTIONS --safe #-}

module ChainSummaryNegative where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.ChainSummary
open import VertexLinkProof using (disjoint)

-- Correct arithmetic alone cannot produce the combined certificate.
falseCombined : combinedTag (checkCombined disjoint) ≡ acceptedTag
falseCombined = refl
