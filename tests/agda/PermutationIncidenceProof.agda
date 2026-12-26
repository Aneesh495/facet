{-# OPTIONS --safe #-}

module PermutationIncidenceProof where

open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.Connectedness using (EdgeOccurrence; edgeFirst)
open import Facet.Topology.FacePermutation
open import Facet.Topology.PermutationIncidence
open import Facet.Topology.ChainSummary using (faceSideCount; edgeSideCount)
open import Facet.Topology.IncidenceCardinality using (pairedSideEquality)
open import IncidenceCardinalityProof using (oppositeFaces; acceptedWitness)

genericOccurrence : {fs gs : List ChainTriangle} {e : ChainEdge} →
  FacePermutation fs gs →
  EdgeOccurrence e (chainBoundary fs) → EdgeOccurrence e (chainBoundary gs)
genericOccurrence = permutationOccurrence

genericWitness : {fs gs : List ChainTriangle} →
  FacePermutation fs gs →
  PairedIncidence (chainBoundary fs) (chainBoundary fs) →
  PairedIncidence (chainBoundary gs) (chainBoundary gs)
genericWitness = transportPaired

swapped : List ChainTriangle
swapped = chainTriangle 2 1 0 ∷ chainTriangle 0 1 2 ∷ []

p : FacePermutation oppositeFaces swapped
p = permSwap (chainTriangle 0 1 2) (chainTriangle 2 1 0) []

firstMoved : EdgeOccurrence (chainEdge 0 1) (chainBoundary swapped)
firstMoved = permutationOccurrence p edgeFirst

moved : PairedIncidence (chainBoundary swapped) (chainBoundary swapped)
moved = transportPaired p (acceptedWitness (closedEdgeWitness oppositeFaces) refl)

restored : PairedIncidence (chainBoundary oppositeFaces) (chainBoundary oppositeFaces)
restored = restorePaired p moved

sides : faceSideCount swapped ≡ edgeSideCount swapped
sides = pairedSideEquality swapped moved

emptyMoved : PairedIncidence [] []
emptyMoved = transportPaired {fs = []} {gs = []} permRefl pairedEmpty
