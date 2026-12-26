{-# OPTIONS --safe #-}

module EdgeClassesProof where

open import Agda.Builtin.Nat using (Nat; _*_)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.ChainSummary
open import Facet.Topology.EdgeClasses
open import VertexLinkProof using (tetra; disjoint; touching)

reverseClass : SameUnordered (chainEdge 9 2) (chainEdge 2 9)
reverseClass = canonicalComplete (chainEdge 9 2) (chainEdge 2 9) refl

classRoundtrip : canonicalEdge (chainEdge 9 2) ≡ canonicalEdge (chainEdge 2 9)
classRoundtrip = canonicalSound reverseClass

tetraPartition : sumClassCounts (actualEdges tetra)
  (normalizedEdges (chainBoundary tetra)) ≡ 12
tetraPartition = actualPartition tetra

touchingPartition : sumClassCounts (actualEdges touching)
  (normalizedEdges (chainBoundary touching)) ≡ 24
touchingPartition = actualPartition touching

disjointPartition : sumClassCounts (actualEdges disjoint)
  (normalizedEdges (chainBoundary disjoint)) ≡ 24
disjointPartition = actualPartition disjoint

degenerate : List ChainTriangle
degenerate = chainTriangle 0 0 0 ∷ chainTriangle 0 0 0 ∷ []

-- A single unordered class still contains all six boundary occurrences.
repeatedPartition : sumClassCounts (actualEdges degenerate)
  (normalizedEdges (chainBoundary degenerate)) ≡ 6
repeatedPartition = actualPartition degenerate

genericPartition : (faces : List ChainTriangle) →
  sumClassCounts (actualEdges faces) (normalizedEdges (chainBoundary faces)) ≡
  listCount faces * 3
genericPartition = actualPartition
