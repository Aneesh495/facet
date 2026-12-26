{-# OPTIONS --safe #-}

module Facet.Topology.PairedEuler where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.List using (List)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.ChainSummary
open import Facet.Topology.EdgeClasses
open import Facet.Topology.IncidenceCardinality

-- A constructive half, derived from the even-face witness rather than a
-- truncating division. The recovered half is exact for its index.
halfCount : {n : Nat} → EvenCount n → Nat
halfCount evenZero = zero
halfCount (evenStep w) = suc (halfCount w)

halfDouble : {n : Nat} (w : EvenCount n) → n ≡ halfCount w * 2
halfDouble evenZero = refl
halfDouble (evenStep w) = mapEquality (λ n → suc (suc n)) (halfDouble w)

tripleOfDouble : (h : Nat) → (h * 2) * 3 ≡ (h * 3) * 2
tripleOfDouble zero = refl
tripleOfDouble (suc h) rewrite tripleOfDouble h = refl

sucInject : {a b : Nat} → suc a ≡ suc b → a ≡ b
sucInject refl = refl

doubleInjective : (a b : Nat) → a * 2 ≡ b * 2 → a ≡ b
doubleInjective zero zero p = refl
doubleInjective zero (suc b) ()
doubleInjective (suc a) zero ()
doubleInjective (suc a) (suc b) p =
  mapEquality suc (doubleInjective a b (sucInject (sucInject p)))

-- Given the actual paired incidence witness, E = 3H where H is the
-- exact half of F. This follows from 3F = 2E by injectivity of doubling.
pairedEdgeTriple : (faces : List ChainTriangle)
  (paired : PairedIncidence (chainBoundary faces) (chainBoundary faces)) →
  listCount (actualEdges faces) ≡ halfCount (pairedFaceEven faces paired) * 3
pairedEdgeTriple faces paired =
  doubleInjective (listCount (actualEdges faces)) (halfCount (pairedFaceEven faces paired) * 3)
    (eqTrans (eqSym (pairedCardinality faces paired))
      (eqTrans (mapEquality (λ n → n * 3) (halfDouble (pairedFaceEven faces paired)))
               (tripleOfDouble (halfCount (pairedFaceEven faces paired)))))

-- Signed differences cancel a common summand. This handles both signs,
-- not just cases where the difference is nonnegative.
cancelCommon : (k a b : Nat) →
  signedDifference (k + a) (k + b) ≡ signedDifference a b
cancelCommon zero a b = refl
cancelCommon (suc k) a b = cancelCommon k a b

signedHalf : (v h : Nat) →
  signedDifference (v + h * 2) (h * 3) ≡ signedDifference v h
signedHalf v h
  rewrite mulSuc h 2 | plusComm h (h * 2) | plusComm v (h * 2) =
    cancelCommon (h * 2) v h

-- This is exact signed arithmetic on actual finite symbolic counts. It
-- does not classify topology, prove link validity, or imply geometry.
pairedEuler : (faces : List ChainTriangle)
  (paired : PairedIncidence (chainBoundary faces) (chainBoundary faces)) →
  euler faces ≡ signedDifference (ChainCounts.vertices (counts faces))
                                (halfCount (pairedFaceEven faces paired))
pairedEuler faces paired =
  let v = ChainCounts.vertices (counts faces)
      h = halfCount (pairedFaceEven faces paired)
      e = listCount (actualEdges faces)
  in eqTrans
       (mapEquality (λ f → signedDifference (v + f) e)
                    (halfDouble (pairedFaceEven faces paired)))
       (eqTrans (mapEquality (λ n → signedDifference (v + h * 2) n)
                             (pairedEdgeTriple faces paired))
                (signedHalf v h))
