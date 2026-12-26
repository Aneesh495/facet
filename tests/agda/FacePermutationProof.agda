{-# OPTIONS --safe #-}

module FacePermutationProof where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.ChainSummary using (listCount)
open import Facet.Topology.FacePermutation

genericPair : (a b : Nat) {fs gs : List ChainTriangle} →
  FacePermutation fs gs →
  directedMultiplicity a b (chainBoundary fs) ≡
  directedMultiplicity a b (chainBoundary gs)
genericPair = directedPermutation

genericFaceCount : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → listCount fs ≡ listCount gs
genericFaceCount = faceCountPermutation

f g h : ChainTriangle
f = chainTriangle 0 1 2
g = chainTriangle 2 1 0
h = chainTriangle 0 0 1

old new : List ChainTriangle
old = f ∷ g ∷ h ∷ f ∷ []
new = h ∷ f ∷ f ∷ g ∷ []

-- A nontrivial composition of adjacent swaps, retaining repeated faces.
reorder : FacePermutation old new
reorder = permTrans (permCons f (permSwap g h (f ∷ [])))
  (permTrans (permSwap f h (g ∷ f ∷ []))
    (permCons h (permCons f (permSwap g f []))))

allDirected : (a b : Nat) →
  directedMultiplicity a b (chainBoundary old) ≡
  directedMultiplicity a b (chainBoundary new)
allDirected a b = directedPermutation a b reorder

inverseOrder : FacePermutation new old
inverseOrder = reversePermutation reorder

repeatedForward : directedMultiplicity 0 1 (chainBoundary new) ≡ 3
repeatedForward = refl

loopPreserved : directedMultiplicity 0 0 (chainBoundary new) ≡ 1
loopPreserved = refl
