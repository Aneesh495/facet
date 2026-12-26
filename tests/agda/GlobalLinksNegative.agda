{-# OPTIONS --safe #-}

module GlobalLinksNegative where

open import Agda.Builtin.Bool using (true)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.GlobalLinks
open import VertexLinkProof using (touching)

-- A false universal claim: a selected passing vertex cannot hide the bad link.
touchingAllLinks : globalIsAccepted (checkGlobalLinks touching) ≡ true
touchingAllLinks = refl
