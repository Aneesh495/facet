{-# OPTIONS --safe #-}

module Facet.Topology.FacePermutation where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.ChainSummary using (listCount)
open import Facet.Topology.EdgeClasses using (eqSym; eqTrans; mapEquality; plusAssoc; plusComm)

-- The only permitted changes are list reordering, never reversal of an
-- individual triangle or loss/duplication of a face occurrence.
data FacePermutation : List ChainTriangle → List ChainTriangle → Set where
  permRefl : {fs : List ChainTriangle} → FacePermutation fs fs
  permSwap : (f g : ChainTriangle) (fs : List ChainTriangle) →
    FacePermutation (f ∷ g ∷ fs) (g ∷ f ∷ fs)
  permCons : (f : ChainTriangle) {fs gs : List ChainTriangle} →
    FacePermutation fs gs → FacePermutation (f ∷ fs) (f ∷ gs)
  permTrans : {fs gs hs : List ChainTriangle} →
    FacePermutation fs gs → FacePermutation gs hs → FacePermutation fs hs

reversePermutation : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → FacePermutation gs fs
reversePermutation permRefl = permRefl
reversePermutation (permSwap f g fs) = permSwap g f fs
reversePermutation (permCons f p) = permCons f (reversePermutation p)
reversePermutation (permTrans p q) = permTrans (reversePermutation q) (reversePermutation p)

faceCountPermutation : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → listCount fs ≡ listCount gs
faceCountPermutation permRefl = refl
faceCountPermutation (permSwap f g fs) = refl
faceCountPermutation (permCons f p) = mapEquality suc (faceCountPermutation p)
faceCountPermutation (permTrans p q) =
  eqTrans (faceCountPermutation p) (faceCountPermutation q)

-- Directed count distributes over actual append, including repetitions.
directedAppend : (a b : Nat) (xs ys : List ChainEdge) →
  directedMultiplicity a b (appendEdges xs ys) ≡
  directedMultiplicity a b xs + directedMultiplicity a b ys
directedAppend a b [] ys = refl
directedAppend a b (chainEdge c d ∷ xs) ys
  rewrite directedAppend a b xs ys =
    eqSym (plusAssoc (indicator (both (sameVertex a c) (sameVertex b d)))
                     (directedMultiplicity a b xs)
                     (directedMultiplicity a b ys))

faceContribution : (a b : Nat) (f : ChainTriangle) (fs : List ChainTriangle) →
  directedMultiplicity a b (chainBoundary (f ∷ fs)) ≡
  directedMultiplicity a b (triangleBoundary f) +
  directedMultiplicity a b (chainBoundary fs)
faceContribution a b f fs =
  directedAppend a b (triangleBoundary f) (chainBoundary fs)

twoFaceContribution : (a b : Nat) (f g : ChainTriangle) (fs : List ChainTriangle) →
  directedMultiplicity a b (chainBoundary (f ∷ g ∷ fs)) ≡
  directedMultiplicity a b (triangleBoundary f) +
    (directedMultiplicity a b (triangleBoundary g) +
     directedMultiplicity a b (chainBoundary fs))
twoFaceContribution a b f g fs =
  eqTrans (faceContribution a b f (g ∷ fs))
    (mapEquality (λ n → directedMultiplicity a b (triangleBoundary f) + n)
      (faceContribution a b g fs))

swapFront : (a b c : Nat) → a + (b + c) ≡ b + (a + c)
swapFront a b c =
  eqTrans (eqSym (plusAssoc a b c))
    (eqTrans (mapEquality (λ n → n + c) (plusComm a b))
             (plusAssoc b a c))

-- Universal equality for every directed pair under a representation
-- permutation. Individual face orientation and multiplicity are unchanged.
directedPermutation : (a b : Nat) {fs gs : List ChainTriangle} →
  FacePermutation fs gs →
  directedMultiplicity a b (chainBoundary fs) ≡
  directedMultiplicity a b (chainBoundary gs)
directedPermutation a b permRefl = refl
directedPermutation a b (permSwap f g fs) =
  eqTrans (twoFaceContribution a b f g fs)
    (eqTrans
      (swapFront (directedMultiplicity a b (triangleBoundary f))
                 (directedMultiplicity a b (triangleBoundary g))
                 (directedMultiplicity a b (chainBoundary fs)))
      (eqSym (twoFaceContribution a b g f fs)))
directedPermutation a b (permCons f {fs} {gs} p) =
  eqTrans (faceContribution a b f fs)
    (eqTrans
      (mapEquality (λ n → directedMultiplicity a b (triangleBoundary f) + n)
                   (directedPermutation a b p))
      (eqSym (faceContribution a b f gs)))
directedPermutation a b (permTrans p q) =
  eqTrans (directedPermutation a b p) (directedPermutation a b q)
