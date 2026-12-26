{-# OPTIONS --safe #-}

module PairedEulerProof where

open import Agda.Builtin.Nat using (Nat; _*_)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.ChainSummary
open import Facet.Topology.IncidenceCardinality
open import Facet.Topology.PairedEuler
open import IncidenceCardinalityProof using (acceptedWitness; oppositeFaces)
open import VertexLinkProof using (tetra; disjoint; touching)

genericEuler : (faces : List ChainTriangle)
  (paired : PairedIncidence (chainBoundary faces) (chainBoundary faces)) →
  euler faces ≡ signedDifference (ChainCounts.vertices (counts faces))
                                (halfCount (pairedFaceEven faces paired))
genericEuler = pairedEuler

genericEdgeTriple : (faces : List ChainTriangle)
  (paired : PairedIncidence (chainBoundary faces) (chainBoundary faces)) →
  listCount (actualEdges faces) ≡ halfCount (pairedFaceEven faces paired) * 3
genericEdgeTriple = pairedEdgeTriple

tetraEuler : euler tetra ≡ nonnegativeCount 2
tetraEuler = pairedEuler tetra (acceptedWitness (closedEdgeWitness tetra) refl)

oppositeEuler : euler oppositeFaces ≡ nonnegativeCount 2
oppositeEuler = pairedEuler oppositeFaces
  (acceptedWitness (closedEdgeWitness oppositeFaces) refl)

disjointEuler : euler disjoint ≡ nonnegativeCount 4
disjointEuler = pairedEuler disjoint (acceptedWitness (closedEdgeWitness disjoint) refl)

touchingEuler : euler touching ≡ nonnegativeCount 3
touchingEuler = pairedEuler touching (acceptedWitness (closedEdgeWitness touching) refl)

emptyEuler : euler [] ≡ nonnegativeCount 0
emptyEuler = pairedEuler [] pairedEmpty

-- A negative signed arithmetic control, deliberately not a physical chain.
negativeHalf : signedDifference 7 9 ≡ negativeCount 2
negativeHalf = signedHalf 1 3
