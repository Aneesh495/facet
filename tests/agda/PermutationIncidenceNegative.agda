{-# OPTIONS --safe #-}

module PermutationIncidenceNegative where

open import Agda.Builtin.List using ([]; _∷_)
open import Facet.Topology.Boundary
open import Facet.Topology.Connectedness using (EdgeOccurrence; edgeFirst)

-- Reordering cannot introduce an edge with absent symbolic labels.
falseOccurrence : EdgeOccurrence (chainEdge 9 9)
  (chainBoundary (chainTriangle 2 1 0 ∷ []))
falseOccurrence = edgeFirst
