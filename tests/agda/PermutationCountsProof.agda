{-# OPTIONS --safe #-}

module PermutationCountsProof where

open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.GlobalLinks using (actualVertices)
open import Facet.Topology.ChainSummary
open import Facet.Topology.FacePermutation
open import Facet.Topology.PermutationCounts
open import FacePermutationProof using (old; new; reorder)

genericCounts : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → counts fs ≡ counts gs
genericCounts = countsPermutation

genericSigned : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → euler fs ≡ euler gs
genericSigned = eulerPermutation

-- Repeated and degenerate symbolic faces are intentionally retained.
repeatedCounts : counts old ≡ counts new
repeatedCounts = countsPermutation reorder

repeatedEuler : euler old ≡ euler new
repeatedEuler = eulerPermutation reorder

f g : ChainTriangle
f = chainTriangle 0 1 2
g = chainTriangle 1 2 3

original reordered : List ChainTriangle
original = f ∷ g ∷ []
reordered = g ∷ f ∷ []

concrete : counts reordered ≡ chainCounts 4 5 2
concrete = refl

vertexCount : listCount (actualVertices original) ≡ listCount (actualVertices reordered)
vertexCount = vertexCountPermutation (permSwap f g [])

edgeCount : listCount (actualEdges original) ≡ listCount (actualEdges reordered)
edgeCount = edgeCountPermutation (permSwap f g [])

emptyCounts : counts [] ≡ chainCounts 0 0 0
emptyCounts = refl
