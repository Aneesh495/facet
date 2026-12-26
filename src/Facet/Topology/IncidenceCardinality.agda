{-# OPTIONS --safe #-}

module Facet.Topology.IncidenceCardinality where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.Connectedness using (EdgeOccurrence; edgeFirst; edgeRest)
open import Facet.Topology.ChainSummary
open import Facet.Topology.EdgeClasses
open import Facet.Topology.PairedClasses

-- Summing a constant per-class count over the actual list counts every
-- entry exactly twice. Uniqueness and coverage come from actualPartition.
sumClassTwos : (keys es : List ChainEdge) →
  ({e : ChainEdge} → EdgeOccurrence e keys → edgeMultiplicity e es ≡ 2) →
  sumClassCounts keys es ≡ listCount keys * 2
sumClassTwos [] es each = refl
sumClassTwos (key ∷ keys) es each
  rewrite each edgeFirst | sumClassTwos keys es (λ p → each (edgeRest p)) = refl

-- A general double-counting theorem, conditional only on the actual
-- chain's paired-incidence witness. The checked ratio is not a premise.
pairedCardinality : (faces : List ChainTriangle) →
  PairedIncidence (chainBoundary faces) (chainBoundary faces) →
  listCount faces * 3 ≡ listCount (actualEdges faces) * 2
pairedCardinality faces paired =
  eqTrans (eqSym (actualPartition faces))
          (sumClassTwos (actualEdges faces) (normalizedEdges (chainBoundary faces))
                        (actualClassTwo faces paired))

mulZero : (a : Nat) → a * zero ≡ zero
mulZero zero = refl
mulZero (suc a) rewrite mulZero a = refl

-- Natural multiplication in the other argument, using the already proved
-- commutativity and associativity of addition.
mulSuc : (a b : Nat) → a * suc b ≡ a + a * b
mulSuc zero b = refl
mulSuc (suc a) b rewrite mulSuc a b =
  mapEquality suc
    (eqTrans (eqSym (plusAssoc b a (a * b)))
      (eqTrans (mapEquality (λ q → q + a * b) (plusComm b a))
               (plusAssoc a b (a * b))))

mulComm : (a b : Nat) → a * b ≡ b * a
mulComm zero b rewrite mulZero b = refl
mulComm (suc a) b rewrite mulComm a b | mulSuc b a = refl

-- State the result in the same orientation as the existing checked
-- count fields. This does not change the combined checker's API.
pairedSideEquality : (faces : List ChainTriangle) →
  PairedIncidence (chainBoundary faces) (chainBoundary faces) →
  faceSideCount faces ≡ edgeSideCount faces
pairedSideEquality faces paired =
  eqTrans (mulComm 3 (listCount faces))
    (eqTrans (pairedCardinality faces paired)
             (mulComm (listCount (actualEdges faces)) 2))

-- Another consequence: paired incidence forces an even number of faces.
-- The indexed witness has no constructor for an odd natural number.
data EvenCount : Nat → Set where
  evenZero : EvenCount zero
  evenStep : {n : Nat} → EvenCount n → EvenCount (suc (suc n))

evenDouble : (n : Nat) → EvenCount (n * 2)
evenDouble zero = evenZero
evenDouble (suc n) = evenStep (evenDouble n)

tripleEven : (n : Nat) → EvenCount (n * 3) → EvenCount n
tripleEven zero w = evenZero
tripleEven (suc zero) (evenStep ())
tripleEven (suc (suc n)) (evenStep (evenStep (evenStep w))) =
  evenStep (tripleEven n w)

transportEven : {a b : Nat} → a ≡ b → EvenCount a → EvenCount b
transportEven refl w = w

pairedFaceEven : (faces : List ChainTriangle) →
  PairedIncidence (chainBoundary faces) (chainBoundary faces) →
  EvenCount (listCount faces)
pairedFaceEven faces paired =
  tripleEven (listCount faces)
    (transportEven (eqSym (pairedCardinality faces paired))
                   (evenDouble (listCount (actualEdges faces))))
