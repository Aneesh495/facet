{-# OPTIONS --safe #-}

module Facet.Topology.EdgeClasses where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.GlobalLinks using (VertexDecision; yesVertex; noVertex; Impossible)
open import Facet.Topology.Connectedness using (EdgeOccurrence; edgeFirst; edgeRest)
open import Facet.Topology.ChainSummary

absurd : {A : Set} → Impossible → A
absurd ()

eqSym : {A : Set} {a b : A} → a ≡ b → b ≡ a
eqSym refl = refl

eqTrans : {A : Set} {a b c : A} → a ≡ b → b ≡ c → a ≡ c
eqTrans refl q = q

mapEquality : {A B : Set} (f : A → B) {x y : A} → x ≡ y → f x ≡ f y
mapEquality f refl = refl

-- The unordered class relation allows only identical endpoints or their
-- reversal. In particular the normalization may not merge distinct pairs.
data SameUnordered : ChainEdge → ChainEdge → Set where
  sameOrdered : {a b : Nat} → SameUnordered (chainEdge a b) (chainEdge a b)
  reversedOrder : {a b : Nat} → SameUnordered (chainEdge a b) (chainEdge b a)

liftOrientation : {a b c d : Nat} →
  SameUnordered (chainEdge a b) (chainEdge c d) →
  SameUnordered (chainEdge (suc a) (suc b)) (chainEdge (suc c) (suc d))
liftOrientation sameOrdered = sameOrdered
liftOrientation reversedOrder = reversedOrder

canonicalRepresents : (a b : Nat) →
  SameUnordered (chainEdge a b) (canonicalEdge (chainEdge a b))
canonicalRepresents zero b = sameOrdered
canonicalRepresents (suc a) zero = reversedOrder
canonicalRepresents (suc a) (suc b) = liftOrientation (canonicalRepresents a b)

orientationSym : {e f : ChainEdge} → SameUnordered e f → SameUnordered f e
orientationSym sameOrdered = sameOrdered
orientationSym reversedOrder = reversedOrder

orientationTrans : {e f g : ChainEdge} →
  SameUnordered e f → SameUnordered f g → SameUnordered e g
orientationTrans sameOrdered q = q
orientationTrans reversedOrder sameOrdered = reversedOrder
orientationTrans reversedOrder reversedOrder = sameOrdered

transportOrientation : {e f g : ChainEdge} →
  SameUnordered e f → f ≡ g → SameUnordered e g
transportOrientation p refl = p

canonicalComplete : (e f : ChainEdge) →
  canonicalEdge e ≡ canonicalEdge f → SameUnordered e f
canonicalComplete (chainEdge a b) (chainEdge c d) eq =
  orientationTrans (transportOrientation (canonicalRepresents a b) eq)
                   (orientationSym (canonicalRepresents c d))

canonicalSound : {e f : ChainEdge} → SameUnordered e f →
  canonicalEdge e ≡ canonicalEdge f
canonicalSound sameOrdered = refl
canonicalSound (reversedOrder {a} {b}) = orientationIndependent a b

-- Count actual occurrences in a list, rather than the number of distinct
-- classes. The following partition identity is independent of incidence.
edgeFlag : ChainEdge → ChainEdge → Bool
edgeFlag e f with edgeEquality e f
... | yesVertex _ = true
... | noVertex _ = false

edgeFlagSym : (e f : ChainEdge) → edgeFlag e f ≡ edgeFlag f e
edgeFlagSym e f with edgeEquality e f | edgeEquality f e
... | yesVertex refl | yesVertex _ = refl
... | yesVertex refl | noVertex neq = absurd (neq refl)
... | noVertex neq | yesVertex refl = absurd (neq refl)
... | noVertex _ | noVertex _ = refl

edgeMultiplicity : ChainEdge → List ChainEdge → Nat
edgeMultiplicity e [] = zero
edgeMultiplicity e (f ∷ es) =
  indicator (edgeFlag e f) + edgeMultiplicity e es

countAbsent : (e : ChainEdge) (es : List ChainEdge) →
  (EdgeOccurrence e es → Impossible) → edgeMultiplicity e es ≡ zero
countAbsent e [] absent = refl
countAbsent e (f ∷ es) absent with edgeEquality e f
... | yesVertex refl = absurd (absent edgeFirst)
... | noVertex _ = countAbsent e es (λ p → absent (edgeRest p))

countUniqueMember : {e : ChainEdge} {es : List ChainEdge} →
  UniqueEdges es → EdgeOccurrence e es → edgeMultiplicity e es ≡ 1
countUniqueMember uniqueEmpty ()
countUniqueMember {es = e ∷ es} (uniqueCons absent u) edgeFirst with edgeEquality e e
... | yesVertex _ rewrite countAbsent e es absent = refl
... | noVertex neq = absurd (neq refl)
countUniqueMember {e = e} {es = f ∷ es} (uniqueCons absent u) (edgeRest p)
  with edgeEquality e f
... | yesVertex refl = absurd (absent p)
... | noVertex _ = countUniqueMember u p

plusZero : (a : Nat) → a + zero ≡ a
plusZero zero = refl
plusZero (suc a) rewrite plusZero a = refl

plusSuc : (a b : Nat) → a + suc b ≡ suc (a + b)
plusSuc zero b = refl
plusSuc (suc a) b rewrite plusSuc a b = refl

plusComm : (a b : Nat) → a + b ≡ b + a
plusComm zero b rewrite plusZero b = refl
plusComm (suc a) b rewrite plusSuc b a | plusComm a b = refl

plusAssoc : (a b c : Nat) → (a + b) + c ≡ a + (b + c)
plusAssoc zero b c = refl
plusAssoc (suc a) b c rewrite plusAssoc a b c = refl

swapMiddle : (a b c d : Nat) →
  (a + b) + (c + d) ≡ (a + c) + (b + d)
swapMiddle a b c d =
  eqTrans (plusAssoc a b (c + d))
    (eqTrans
      (mapEquality (λ x → a + x)
        (eqTrans (eqSym (plusAssoc b c d))
          (eqTrans (mapEquality (λ x → x + d) (plusComm b c))
                   (plusAssoc c b d))))
      (eqSym (plusAssoc a c (b + d))))

sumClassCounts : List ChainEdge → List ChainEdge → Nat
sumClassCounts [] es = zero
sumClassCounts (key ∷ keys) es =
  edgeMultiplicity key es + sumClassCounts keys es

sumEmpty : (keys : List ChainEdge) → sumClassCounts keys [] ≡ zero
sumEmpty [] = refl
sumEmpty (k ∷ keys) rewrite sumEmpty keys = refl

-- Add a single input occurrence; the summation distributes over exactly
-- that occurrence, independently of the ordering of the class keys.
sumCons : (keys : List ChainEdge) (e : ChainEdge) (es : List ChainEdge) →
  sumClassCounts keys (e ∷ es) ≡ edgeMultiplicity e keys + sumClassCounts keys es
sumCons [] e es = refl
sumCons (key ∷ keys) e es
  rewrite sumCons keys e es | edgeFlagSym key e =
    swapMiddle (indicator (edgeFlag e key)) (edgeMultiplicity key es)
               (edgeMultiplicity e keys) (sumClassCounts keys es)

-- Every input occurrence contributes exactly once when the class key list
-- has no duplicates and covers the entire input list.
sumCovered : (keys es : List ChainEdge) → UniqueEdges keys →
  ({e : ChainEdge} → EdgeOccurrence e es → EdgeOccurrence e keys) →
  sumClassCounts keys es ≡ listCount es
sumCovered keys [] u covers = sumEmpty keys
sumCovered keys (e ∷ es) u covers
  rewrite sumCons keys e es | countUniqueMember u (covers edgeFirst)
        | sumCovered keys es u (λ p → covers (edgeRest p)) = refl

normalizedLength : (es : List ChainEdge) → listCount (normalizedEdges es) ≡ listCount es
normalizedLength [] = refl
normalizedLength (e ∷ es) rewrite normalizedLength es = refl

boundaryCardinality : (faces : List ChainTriangle) →
  listCount (chainBoundary faces) ≡ listCount faces * 3
boundaryCardinality [] = refl
boundaryCardinality (chainTriangle a b c ∷ faces)
  rewrite boundaryCardinality faces = refl

-- Generic double-counting identity on the actual canonical edge classes.
-- This does not assert each class has two members; that is a separate
-- incidence-to-class-multiplicity theorem.
actualPartition : (faces : List ChainTriangle) →
  sumClassCounts (actualEdges faces) (normalizedEdges (chainBoundary faces)) ≡
  listCount faces * 3
actualPartition faces =
  eqTrans
    (sumCovered (actualEdges faces) (normalizedEdges (chainBoundary faces))
      (actualEdgesUnique faces)
      (λ p → dedupEdgesCoverage (normalizedEdges (chainBoundary faces)) p))
    (eqTrans (normalizedLength (chainBoundary faces)) (boundaryCardinality faces))
