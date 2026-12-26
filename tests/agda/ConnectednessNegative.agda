{-# OPTIONS --safe #-}

module ConnectednessNegative where

open import Agda.Builtin.Bool using (true)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Connectedness
open import VertexLinkProof using (disjoint)

falseConnected : reachAccepted (checkConnected disjoint) ≡ true
falseConnected = refl
