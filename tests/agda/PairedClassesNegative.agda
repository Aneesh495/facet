{-# OPTIONS --safe #-}

module PairedClassesNegative where
open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.ChainSummary
open import Facet.Topology.EdgeClasses

falsePair : edgeMultiplicity (canonicalEdge (chainEdge 0 1))
  (normalizedEdges (chainEdge 0 1 ∷ [])) ≡ 2
falsePair = refl
