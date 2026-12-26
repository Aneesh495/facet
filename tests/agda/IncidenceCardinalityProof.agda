{-# OPTIONS --safe #-}

module IncidenceCardinalityProof where

open import Agda.Builtin.Nat using (Nat; _*_)
open import Agda.Builtin.Bool using (true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.ChainSummary
open import Facet.Topology.IncidenceCardinality
open import VertexLinkProof using (tetra; disjoint; touching)

-- Obtain a real dependent incidence witness from a proven accepted result.
acceptedWitness : {W : Set} (result : IncidenceResult W) →
  incidenceIsAccepted result ≡ true → W
acceptedWitness (incidenceAccepted w) p = w
acceptedWitness (incidenceRejected reason) ()

genericCardinality : (faces : List ChainTriangle) →
  PairedIncidence (chainBoundary faces) (chainBoundary faces) →
  listCount faces * 3 ≡ listCount (actualEdges faces) * 2
genericCardinality = pairedCardinality

genericEven : (faces : List ChainTriangle) →
  PairedIncidence (chainBoundary faces) (chainBoundary faces) →
  EvenCount (listCount faces)
genericEven = pairedFaceEven

tetraSides : faceSideCount tetra ≡ edgeSideCount tetra
tetraSides = pairedSideEquality tetra (acceptedWitness (closedEdgeWitness tetra) refl)

tetraEven : EvenCount 4
tetraEven = pairedFaceEven tetra (acceptedWitness (closedEdgeWitness tetra) refl)

disjointSides : faceSideCount disjoint ≡ edgeSideCount disjoint
disjointSides = pairedSideEquality disjoint (acceptedWitness (closedEdgeWitness disjoint) refl)

touchingEven : EvenCount 8
touchingEven = pairedFaceEven touching (acceptedWitness (closedEdgeWitness touching) refl)

emptyEven : EvenCount 0
emptyEven = pairedFaceEven [] pairedEmpty

oppositeFaces : List ChainTriangle
oppositeFaces = chainTriangle 0 1 2 ∷ chainTriangle 2 1 0 ∷ []

oppositeSides : faceSideCount oppositeFaces ≡ edgeSideCount oppositeFaces
oppositeSides = pairedSideEquality oppositeFaces
  (acceptedWitness (closedEdgeWitness oppositeFaces) refl)

sameOrientation : List ChainTriangle
sameOrientation = chainTriangle 0 1 2 ∷ chainTriangle 0 1 2 ∷ []

-- Arithmetic equality is insufficient for incidence, even when the face
-- count is even. This directly refutes the converse of the theorem.
arithmeticOnly : faceSideCount sameOrientation ≡ edgeSideCount sameOrientation
arithmeticOnly = refl

notPaired : incidenceIsAccepted (closedEdgeWitness sameOrientation) ≡ false
notPaired = refl
