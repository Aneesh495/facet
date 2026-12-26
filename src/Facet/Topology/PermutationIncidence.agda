{-# OPTIONS --safe #-}

module Facet.Topology.PermutationIncidence where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.Bool using (false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.Connectedness using (EdgeOccurrence; edgeFirst; edgeRest)
open import Facet.Topology.EdgeClasses using (eqSym; eqTrans)
open import Facet.Topology.FacePermutation

-- Membership witnesses are indexed by the actual ordered list. Splitting
-- append recovers the occurrence's original side, without counting or search.
data InEither (e : ChainEdge) (xs ys : List ChainEdge) : Set where
  inLeft : EdgeOccurrence e xs → InEither e xs ys
  inRight : EdgeOccurrence e ys → InEither e xs ys

splitAppend : (xs ys : List ChainEdge) {e : ChainEdge} →
  EdgeOccurrence e (appendEdges xs ys) → InEither e xs ys
splitAppend [] ys p = inRight p
splitAppend (x ∷ xs) ys edgeFirst = inLeft edgeFirst
splitAppend (x ∷ xs) ys (edgeRest p) with splitAppend xs ys p
... | inLeft q = inLeft (edgeRest q)
... | inRight q = inRight q

appendLeft : (xs ys : List ChainEdge) {e : ChainEdge} →
  EdgeOccurrence e xs → EdgeOccurrence e (appendEdges xs ys)
appendLeft [] ys ()
appendLeft (x ∷ xs) ys edgeFirst = edgeFirst
appendLeft (x ∷ xs) ys (edgeRest p) = edgeRest (appendLeft xs ys p)

appendRight : (xs ys : List ChainEdge) {e : ChainEdge} →
  EdgeOccurrence e ys → EdgeOccurrence e (appendEdges xs ys)
appendRight [] ys p = p
appendRight (x ∷ xs) ys p = edgeRest (appendRight xs ys p)

swapOccurrence : (f g : ChainTriangle) (fs : List ChainTriangle) {e : ChainEdge} →
  EdgeOccurrence e (chainBoundary (f ∷ g ∷ fs)) →
  EdgeOccurrence e (chainBoundary (g ∷ f ∷ fs))
swapOccurrence f g fs p with splitAppend (triangleBoundary f) (chainBoundary (g ∷ fs)) p
... | inLeft q = appendRight (triangleBoundary g) (chainBoundary (f ∷ fs))
                   (appendLeft (triangleBoundary f) (chainBoundary fs) q)
... | inRight q with splitAppend (triangleBoundary g) (chainBoundary fs) q
...   | inLeft r = appendLeft (triangleBoundary g) (chainBoundary (f ∷ fs)) r
...   | inRight r = appendRight (triangleBoundary g) (chainBoundary (f ∷ fs))
                       (appendRight (triangleBoundary f) (chainBoundary fs) r)

-- Transport each individual proof of occurrence through a reordering.
permutationOccurrence : {fs gs : List ChainTriangle} {e : ChainEdge} →
  FacePermutation fs gs →
  EdgeOccurrence e (chainBoundary fs) → EdgeOccurrence e (chainBoundary gs)
permutationOccurrence permRefl p = p
permutationOccurrence (permSwap f g fs) p = swapOccurrence f g fs p
permutationOccurrence (permCons f {fs} {gs} q) p
  with splitAppend (triangleBoundary f) (chainBoundary fs) p
... | inLeft m = appendLeft (triangleBoundary f) (chainBoundary gs) m
... | inRight m = appendRight (triangleBoundary f) (chainBoundary gs)
                     (permutationOccurrence q m)
permutationOccurrence (permTrans p q) m =
  permutationOccurrence q (permutationOccurrence p m)

record PairEvidence (whole : List ChainEdge) (a b : Nat) : Set where
  constructor pairEvidence
  field
    distinct : sameVertex a b ≡ false
    forwardCount : directedMultiplicity a b whole ≡ 1
    reverseCount : directedMultiplicity b a whole ≡ 1

-- Retrieve the edge's actual dependent evidence from the original witness.
pairAt : {whole es : List ChainEdge} {a b : Nat} →
  PairedIncidence whole es → EdgeOccurrence (chainEdge a b) es →
  PairEvidence whole a b
pairAt pairedEmpty ()
pairAt (pairedEdge distinct fwd rev tail) edgeFirst =
  pairEvidence distinct fwd rev
pairAt (pairedEdge distinct fwd rev tail) (edgeRest p) = pairAt tail p

buildPaired : (whole es : List ChainEdge) →
  ({a b : Nat} → EdgeOccurrence (chainEdge a b) es → PairEvidence whole a b) →
  PairedIncidence whole es
buildPaired whole [] each = pairedEmpty
buildPaired whole (chainEdge a b ∷ es) each with each edgeFirst
... | pairEvidence distinct fwd rev =
  pairedEdge distinct fwd rev (buildPaired whole es (λ m → each (edgeRest m)))

movePair : {fs gs : List ChainTriangle} {a b : Nat} →
  FacePermutation fs gs → PairEvidence (chainBoundary fs) a b →
  PairEvidence (chainBoundary gs) a b
movePair {a = a} {b = b} p (pairEvidence distinct fwd rev) =
  pairEvidence distinct
    (eqTrans (eqSym (directedPermutation a b p)) fwd)
    (eqTrans (eqSym (directedPermutation b a p)) rev)

-- Build a witness for the new boundary, not a call to the decision checker.
-- Every new edge is traced back to the actual old occurrence, then both
-- counts move by the general permutation theorem.
transportPaired : {fs gs : List ChainTriangle} →
  FacePermutation fs gs →
  PairedIncidence (chainBoundary fs) (chainBoundary fs) →
  PairedIncidence (chainBoundary gs) (chainBoundary gs)
transportPaired {fs} {gs} p paired =
  buildPaired (chainBoundary gs) (chainBoundary gs)
    (λ m → movePair p (pairAt paired (permutationOccurrence (reversePermutation p) m)))

restorePaired : {fs gs : List ChainTriangle} →
  FacePermutation fs gs →
  PairedIncidence (chainBoundary gs) (chainBoundary gs) →
  PairedIncidence (chainBoundary fs) (chainBoundary fs)
restorePaired p = transportPaired (reversePermutation p)
