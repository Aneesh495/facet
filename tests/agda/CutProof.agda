{-# OPTIONS --safe #-}

module CutProof where

open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.GlobalLinks
open import Facet.Topology.Connectedness
open import Facet.Topology.Cut
open import VertexLinkProof using (tetra; touching; disjoint)
open import ConnectednessProof using (chainFaces)

tetraConnected : outcomeTag (classifyConnectivity tetra) ≡ connectedTag
tetraConnected = refl

twoComponentsSeparated : outcomeTag (classifyConnectivity disjoint) ≡ separatedTag
twoComponentsSeparated = refl

touchingConnected : outcomeTag (classifyConnectivity touching) ≡ connectedTag
touchingConnected = refl

emptyUnknown : outcomeTag (classifyConnectivity []) ≡ unknownTag
emptyUnknown = refl

tetraZeroFuelUnknown : outcomeTag (classifyWithFuel 0 tetra) ≡ unknownTag
tetraZeroFuelUnknown = refl

disjointZeroFuelUnknown : outcomeTag (classifyWithFuel 0 disjoint) ≡ unknownTag
disjointZeroFuelUnknown = refl

disjointOneFuelSeparated : outcomeTag (classifyWithFuel 1 disjoint) ≡ separatedTag
disjointOneFuelSeparated = refl

chainInsufficientFuel : outcomeTag (classifyWithFuel 1 chainFaces) ≡ unknownTag
chainInsufficientFuel = refl

chainEnoughFuel : outcomeTag (classifyWithFuel 3 chainFaces) ≡ connectedTag
chainEnoughFuel = refl

zeroOnly : Nat → Bool
zeroOnly zero = true
zeroOnly (suc _) = false

crossingCutRejected : cutPresent
  (certifyCut tetra 0 1 memberFirst (memberRest (memberRest memberFirst)) zeroOnly) ≡ false
crossingCutRejected = refl

-- Consumer theorem: no claimed cut can coexist with an actual path.
disjointNoCross : (cert : SeparationCertificate disjoint) →
  Path (chainBoundary disjoint)
    (SeparationCertificate.root cert) (SeparationCertificate.target cert) → Impossible
disjointNoCross = separationNoPath

wholeSide : Nat → Bool
wholeSide _ = true

backwardPreserved : wholeSide 5 ≡ true
backwardPreserved = pathInside {inside = wholeSide} {root = 2} {v = 5}
  (closedEdge {a = 5} {b = 2} {es = []} refl closedEmpty)
  refl (backwardPath rootPath edgeFirst)
