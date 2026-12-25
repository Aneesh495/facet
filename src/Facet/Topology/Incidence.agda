{-# OPTIONS --safe #-}

module Facet.Topology.Incidence where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (Maybe; just; nothing)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary

both : Bool → Bool → Bool
both false _ = false
both true b = b

-- Count each directed edge, including repeated occurrences.
-- The universe is the complete abstract chain boundary, not a subset.
directedMultiplicity : Nat → Nat → List ChainEdge → Nat
directedMultiplicity a b [] = zero
directedMultiplicity a b (chainEdge c d ∷ rest) =
  indicator (both (sameVertex a c) (sameVertex b d)) +
  directedMultiplicity a b rest

nonLoop : (a b : Nat) → Maybe (sameVertex a b ≡ false)
nonLoop a b with sameVertex a b
... | false = just refl
... | true = nothing

exactlyOne : (n : Nat) → Maybe (n ≡ 1)
exactlyOne zero = nothing
exactlyOne (suc zero) = just refl
exactlyOne (suc (suc n)) = nothing

-- An inductive witness for every listed edge against the same full universe.
-- A successful check supplies proofs, not an unrelated Boolean assertion.
data PairedIncidence (whole : List ChainEdge) : List ChainEdge → Set where
  pairedEmpty : PairedIncidence whole []
  pairedEdge : {a b : Nat} {rest : List ChainEdge} →
    sameVertex a b ≡ false →
    directedMultiplicity a b whole ≡ 1 →
    directedMultiplicity b a whole ≡ 1 →
    PairedIncidence whole rest →
    PairedIncidence whole (chainEdge a b ∷ rest)

data IncidenceFailure : Set where
  loopEdge : Nat → IncidenceFailure
  forwardMultiplicity : Nat → Nat → Nat → IncidenceFailure
  reverseMultiplicity : Nat → Nat → Nat → IncidenceFailure

data IncidenceResult (Witness : Set) : Set where
  incidenceAccepted : Witness → IncidenceResult Witness
  incidenceRejected : IncidenceFailure → IncidenceResult Witness

checkAgainst : (whole edges : List ChainEdge) → IncidenceResult (PairedIncidence whole edges)
checkAgainst whole [] = incidenceAccepted pairedEmpty
checkAgainst whole (chainEdge a b ∷ rest) with nonLoop a b
... | nothing = incidenceRejected (loopEdge a)
... | just distinct with exactlyOne (directedMultiplicity a b whole)
...   | nothing = incidenceRejected (forwardMultiplicity a b (directedMultiplicity a b whole))
...   | just fwd with exactlyOne (directedMultiplicity b a whole)
...     | nothing = incidenceRejected (reverseMultiplicity a b (directedMultiplicity b a whole))
...     | just rev with checkAgainst whole rest
...       | incidenceRejected reason = incidenceRejected reason
...       | incidenceAccepted tail = incidenceAccepted (pairedEdge distinct fwd rev tail)

-- Deliberately only the edge condition: each directed edge occurs once
-- and its opposite occurs once, with no loops. This does not prove connected
-- topology, the vertex-link condition, orientability of an unspecified
-- complex, embedded geometry, or fitness for a physical application.
-- Empty input satisfies the universal edge condition vacuously.
closedEdgeWitness : (faces : List ChainTriangle) →
  IncidenceResult (PairedIncidence (chainBoundary faces) (chainBoundary faces))
closedEdgeWitness faces = checkAgainst (chainBoundary faces) (chainBoundary faces)

incidenceIsAccepted : {W : Set} → IncidenceResult W → Bool
incidenceIsAccepted (incidenceAccepted _) = true
incidenceIsAccepted (incidenceRejected _) = false

incidenceReason : {W : Set} → IncidenceResult W → Maybe IncidenceFailure
incidenceReason (incidenceAccepted _) = nothing
incidenceReason (incidenceRejected reason) = just reason
