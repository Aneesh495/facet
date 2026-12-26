{-# OPTIONS --safe #-}

module ChainSummaryProof where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.GlobalLinks
open import Facet.Topology.Connectedness
open import Facet.Topology.ChainSummary
open import VertexLinkProof using (tetra; touching; disjoint)

tetraCounts : counts tetra ≡ chainCounts 4 6 4
tetraCounts = refl
tetraEuler : euler tetra ≡ nonnegativeCount 2
tetraEuler = refl
tetraPairedCount : faceSideCount tetra ≡ edgeSideCount tetra
tetraPairedCount = refl
tetraCertified : combinedTag (checkCombined tetra) ≡ acceptedTag
tetraCertified = refl

twoComponentsCounts : counts disjoint ≡ chainCounts 8 12 8
twoComponentsCounts = refl
twoComponentsEuler : euler disjoint ≡ nonnegativeCount 4
twoComponentsEuler = refl
twoComponentsRejected : combinedTag (checkCombined disjoint) ≡ separatedChainTag
twoComponentsRejected = refl
touchingCounts : counts touching ≡ chainCounts 7 12 8
touchingCounts = refl
touchingEuler : euler touching ≡ nonnegativeCount 3
touchingEuler = refl
touchingRejected : combinedTag (checkCombined touching) ≡ linksTag
touchingRejected = refl

openCounts : counts (chainTriangle 0 1 2 ∷ []) ≡ chainCounts 3 3 1
openCounts = refl
openRejected : combinedTag (checkCombined (chainTriangle 0 1 2 ∷ [])) ≡ incidenceTag
openRejected = refl
emptyCounts : counts [] ≡ chainCounts 0 0 0
emptyCounts = refl
emptyRejected : combinedTag (checkCombined []) ≡ linksTag
emptyRejected = refl
zeroFuelUnknown : combinedTag (checkCombinedWithFuel 0 tetra) ≡ unknownChainTag
zeroFuelUnknown = refl

duplicate : List ChainTriangle
duplicate = chainTriangle 0 1 2 ∷ chainTriangle 2 1 0 ∷ []

duplicateCounts : counts duplicate ≡ chainCounts 3 3 2
duplicateCounts = refl
duplicateRejected : combinedTag (checkCombined duplicate) ≡ linksTag
duplicateRejected = refl

-- Signed difference is not truncated at zero.
negativeArithmetic : signedDifference 3 5 ≡ negativeCount 2
negativeArithmetic = refl

sampleDirection : canonicalEdge (chainEdge 9 2) ≡ chainEdge 2 9
sampleDirection = refl

sampleUnique : UniqueEdges (actualEdges tetra)
sampleUnique = actualEdgesUnique tetra

edgeCoverage : EdgeOccurrence (canonicalEdge (chainEdge 0 2)) (actualEdges tetra)
edgeCoverage = actualEdgeCoverage tetra edgeFirst

-- General proof consumers preserve the exact edge list and shared face list.
everyCanonicalHasOrigin : {faces : List ChainTriangle} {e : ChainEdge} →
  EdgeOccurrence e (actualEdges faces) → OriginalEdge e (chainBoundary faces)
everyCanonicalHasOrigin {faces} p = actualEdgeSound faces p

certificateCount : {faces : List ChainTriangle} → CombinedCertificate faces →
  faceSideCount faces ≡ edgeSideCount faces
certificateCount cert = CombinedCertificate.checkedSideEquality cert
