{-# OPTIONS --safe #-}

module IncidenceProof where

open import Agda.Builtin.Bool using (true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (just)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence

face : ChainTriangle
face = chainTriangle 0 1 2

tetra : List ChainTriangle
tetra = chainTriangle 0 2 1 ∷ chainTriangle 0 1 3 ∷
        chainTriangle 1 2 3 ∷ chainTriangle 2 0 3 ∷ []

-- Positive result reduces to a proof-bearing constructor.
orientedTetraHasPairedEdges : incidenceIsAccepted (closedEdgeWitness tetra) ≡ true
orientedTetraHasPairedEdges = refl

openFaceMissingReverse : incidenceReason (closedEdgeWitness (face ∷ [])) ≡
  just (reverseMultiplicity 0 1 0)
openFaceMissingReverse = refl

repeatedOrientationRejected : incidenceReason (closedEdgeWitness (face ∷ face ∷ [])) ≡
  just (forwardMultiplicity 0 1 2)
repeatedOrientationRejected = refl

symbolicLoopRejected : incidenceReason
  (closedEdgeWitness (chainTriangle 0 0 2 ∷ [])) ≡ just (loopEdge 0)
symbolicLoopRejected = refl

twoOppositeFacesPassEdgeCondition : incidenceIsAccepted
  (closedEdgeWitness (face ∷ chainTriangle 2 1 0 ∷ [])) ≡ true
twoOppositeFacesPassEdgeCondition = refl

emptyVacuouslyBalanced : incidenceIsAccepted (closedEdgeWitness []) ≡ true
emptyVacuouslyBalanced = refl
