{-# OPTIONS --safe #-}

module PairedClassesProof where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.Connectedness using (EdgeOccurrence; edgeFirst)
open import Facet.Topology.ChainSummary
open import Facet.Topology.EdgeClasses
open import Facet.Topology.PairedClasses

opposites : List ChainEdge
opposites = chainEdge 0 1 ∷ chainEdge 1 0 ∷ []

pairedOpposites : PairedIncidence opposites opposites
pairedOpposites = pairedEdge refl refl refl (pairedEdge refl refl refl pairedEmpty)

twoOccurrences : edgeMultiplicity (canonicalEdge (chainEdge 0 1))
  (normalizedEdges opposites) ≡ 2
twoOccurrences = pairedClassTwo pairedOpposites edgeFirst

genericClass : (faces : List ChainTriangle) {e : ChainEdge} →
  PairedIncidence (chainBoundary faces) (chainBoundary faces) →
  EdgeOccurrence e (actualEdges faces) →
  edgeMultiplicity e (normalizedEdges (chainBoundary faces)) ≡ 2
genericClass = actualClassTwo
