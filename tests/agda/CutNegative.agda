{-# OPTIONS --safe #-}

module CutNegative where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Cut
open import VertexLinkProof using (tetra)

notASeparation : outcomeTag (classifyConnectivity tetra) ≡ separatedTag
notASeparation = refl
