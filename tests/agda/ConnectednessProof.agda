{-# OPTIONS --safe #-}

module ConnectednessProof where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.Bool using (true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (just)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.GlobalLinks
open import Facet.Topology.Connectedness
open import VertexLinkProof using (tetra; touching; disjoint)

tetraConnected : reachAccepted (checkConnected tetra) ≡ true
tetraConnected = refl

disjointNotCertified : reachAccepted (checkConnected disjoint) ≡ false
disjointNotCertified = refl

disjointLinksPass : globalIsAccepted (checkGlobalLinks disjoint) ≡ true
disjointLinksPass = refl

touchingConnected : reachAccepted (checkConnected touching) ≡ true
touchingConnected = refl

touchingLinksFail : globalIsAccepted (checkGlobalLinks touching) ≡ false
touchingLinksFail = refl

emptyNoRoot : reachReason (checkConnected []) ≡ just noRoot
emptyNoRoot = refl

oneFace : reachAccepted (checkConnected (chainTriangle 9 1 2 ∷ [])) ≡ true
oneFace = refl

zeroFuelNotDisconnected : reachAccepted (checkReachWithFuel 0 tetra) ≡ false
zeroFuelNotDisconnected = refl

chainFaces : List ChainTriangle
chainFaces = chainTriangle 0 1 2 ∷ chainTriangle 2 3 4 ∷ chainTriangle 4 5 6 ∷ []

shortFuel : reachAccepted (checkReachWithFuel 1 chainFaces) ≡ false
shortFuel = refl

enoughFuel : reachAccepted (checkReachWithFuel 3 chainFaces) ≡ true
enoughFuel = refl

noInventedLabels : VertexMember 3 (actualVertices tetra) → VertexMember 3 (faceLabels tetra)
noInventedLabels = dedupSound (faceLabels tetra)

everyRawLabel : (cert : ConnectedCertificate tetra) →
  Path (chainBoundary tetra) (ConnectedCertificate.root cert) 3
everyRawLabel cert = connectedAt cert
  (memberRest (memberRest (memberRest (memberRest (memberRest memberFirst)))))

reverseWitness : Path (chainEdge 5 2 ∷ []) 2 5
reverseWitness = backwardPath rootPath edgeFirst
