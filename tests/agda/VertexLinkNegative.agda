{-# OPTIONS --safe #-}

module VertexLinkNegative where

open import Agda.Builtin.Bool using (true)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.VertexLink
open import VertexLinkProof using (touching)

-- A false local claim: the two cycles at vertex zero cannot be one cycle.
disconnectedLinkIsCycle : linkIsAccepted (checkVertexLink 0 touching) ≡ true
disconnectedLinkIsCycle = refl
