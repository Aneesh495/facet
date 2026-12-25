{-# OPTIONS --safe #-}

module BoundaryProof where

open import Agda.Builtin.Nat using (Nat)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary

face : ChainTriangle
face = chainTriangle 0 1 2

-- Explicit boundary edges must be computed; a constant zero cannot pass.
triangleHasThreeEdges : triangleBoundary face ≡
  (chainEdge 0 1 ∷ chainEdge 1 2 ∷ chainEdge 2 0 ∷ [])
triangleHasThreeEdges = refl

twoFaces : List ChainTriangle
twoFaces = face ∷ chainTriangle 2 1 3 ∷ []

nonzeroCoefficients : vertexBoundary 1 (chainBoundary twoFaces) ≡ coefficient 2 2
nonzeroCoefficients = refl

absentVertex : vertexBoundary 7 (chainBoundary twoFaces) ≡ coefficient 0 0
absentVertex = refl

-- Open edges do not vanish: distinguish the two oriented coefficients.
openEdgeSource : vertexBoundary 0 (chainEdge 0 1 ∷ []) ≡ coefficient 0 1
openEdgeSource = refl

openEdgeTarget : vertexBoundary 1 (chainEdge 0 1 ∷ []) ≡ coefficient 1 0
openEdgeTarget = refl

repeatedFace : vertexBoundary 0
  (chainBoundary (face ∷ face ∷ [])) ≡ coefficient 2 2
repeatedFace = refl

degenerateFace : vertexBoundary 0
  (chainBoundary (chainTriangle 0 0 1 ∷ [])) ≡ coefficient 2 2
degenerateFace = refl

arbitraryChain : (v : Nat) (faces : List ChainTriangle) → BalancedBoundary v faces
arbitraryChain = certifyBoundary
