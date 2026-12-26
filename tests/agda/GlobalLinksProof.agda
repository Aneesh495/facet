{-# OPTIONS --safe #-}

module GlobalLinksProof where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.Bool using (true; false)
open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Maybe using (just)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.VertexLink
open import Facet.Topology.GlobalLinks
open import VertexLinkProof using (tetra; touching; disjoint)

tetraAllLinks : globalIsAccepted (checkGlobalLinks tetra) ≡ true
tetraAllLinks = refl

-- This is a local-condition certificate for the complete vertex set,
-- not a connectedness certificate.
disjointAllLinks : globalIsAccepted (checkGlobalLinks disjoint) ≡ true
disjointAllLinks = refl

sharedVertexRejected : globalReason (checkGlobalLinks touching) ≡
  just (failedVertex 0 (earlyClosure 3))
sharedVertexRejected = refl

emptyRejected : globalReason (checkGlobalLinks []) ≡ just emptyInput
emptyRejected = refl

openRejected : globalReason (checkGlobalLinks (chainTriangle 0 1 2 ∷ [])) ≡
  just (failedVertex 0 (shortLink 1))
openRejected = refl

duplicateRejected : globalReason (checkGlobalLinks
  (chainTriangle 0 1 2 ∷ chainTriangle 2 1 0 ∷ [])) ≡
  just (invalidFaceList (duplicateFace (chainTriangle 0 1 2)))
duplicateRejected = refl

badFaceRejected : globalReason (checkGlobalLinks (chainTriangle 1 1 2 ∷ [])) ≡
  just (invalidFaceList (degenerateFace (chainTriangle 1 1 2)))
badFaceRejected = refl

dedupOrder : dedupVertices (0 ∷ 2 ∷ 1 ∷ 0 ∷ 1 ∷ 2 ∷ []) ≡
  (0 ∷ 1 ∷ 2 ∷ [])
dedupOrder = refl

tetraUnique : UniqueVertices (actualVertices tetra)
tetraUnique = dedupUnique (faceLabels tetra)

firstLabelCovered : VertexMember 0 (actualVertices tetra)
firstLabelCovered = dedupCoverage (faceLabels tetra) memberFirst

lastLabelCovered : VertexMember 3 (actualVertices tetra)
lastLabelCovered = dedupCoverage (faceLabels tetra)
  (memberRest (memberRest (memberRest (memberRest (memberRest memberFirst)))))

pickExample : Pick 1
  (chainEdge 0 1 ∷ chainEdge 1 2 ∷ chainEdge 2 0 ∷ []) 2
  (chainEdge 0 1 ∷ chainEdge 2 0 ∷ [])
pickExample = pickLater pickHere

oneRemoval : lengthEdges (chainEdge 0 1 ∷ chainEdge 1 2 ∷ chainEdge 2 0 ∷ []) ≡ 3
oneRemoval = pickLength pickExample

smallWalk : ClosedWalk 0 0
  (chainEdge 0 1 ∷ chainEdge 1 2 ∷ chainEdge 2 0 ∷ [])
smallWalk = walkStep pickHere (walkStep pickHere (walkStep pickHere walkDone))

countMatchesEdges : walkCount smallWalk ≡ 3
countMatchesEdges = walkLength smallWalk

-- General consumer theorem specialized to an actual symbolic face list.
certificateCoversFirst : GlobalLinkCertificate tetra → LinkCycle (oppositeEdges 0 tetra)
certificateCoversFirst cert = certificateAt cert memberFirst

certificateCoversLast : GlobalLinkCertificate tetra → LinkCycle (oppositeEdges 3 tetra)
certificateCoversLast cert = certificateAt cert
  (memberRest (memberRest (memberRest (memberRest (memberRest memberFirst)))))
