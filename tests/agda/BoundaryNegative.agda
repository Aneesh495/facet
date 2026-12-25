{-# OPTIONS --safe #-}

module BoundaryNegative where

open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary

-- This is deliberately false. The verification harness must reject it.
openEdgeIsBalanced : vertexBoundary 0 (chainEdge 0 1 ∷ []) ≡ coefficient 1 1
openEdgeIsBalanced = refl
