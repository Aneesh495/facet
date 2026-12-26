{-# OPTIONS --safe #-}

module VertexLinkProof where

open import Agda.Builtin.Bool using (true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (just)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.VertexLink

tetra : List ChainTriangle
tetra = chainTriangle 0 2 1 ∷ chainTriangle 0 1 3 ∷
        chainTriangle 1 2 3 ∷ chainTriangle 2 0 3 ∷ []

-- Two oriented simplicial cycles sharing just a symbolic vertex.
touching : List ChainTriangle
touching = chainTriangle 0 2 1 ∷ chainTriangle 0 1 3 ∷
           chainTriangle 1 2 3 ∷ chainTriangle 2 0 3 ∷
           chainTriangle 0 5 4 ∷ chainTriangle 0 4 6 ∷
           chainTriangle 4 5 6 ∷ chainTriangle 5 0 6 ∷ []

disjoint : List ChainTriangle
disjoint = chainTriangle 0 2 1 ∷ chainTriangle 0 1 3 ∷
           chainTriangle 1 2 3 ∷ chainTriangle 2 0 3 ∷
           chainTriangle 7 5 4 ∷ chainTriangle 7 4 6 ∷
           chainTriangle 4 5 6 ∷ chainTriangle 5 7 6 ∷ []

tetra0 : linkIsAccepted (checkVertexLink 0 tetra) ≡ true
tetra0 = refl
tetra1 : linkIsAccepted (checkVertexLink 1 tetra) ≡ true
tetra1 = refl
tetra2 : linkIsAccepted (checkVertexLink 2 tetra) ≡ true
tetra2 = refl
tetra3 : linkIsAccepted (checkVertexLink 3 tetra) ≡ true
tetra3 = refl

twoComponentsPassEdgeCondition : incidenceIsAccepted (closedEdgeWitness touching) ≡ true
twoComponentsPassEdgeCondition = refl

sharedVertexHasTwoCycles : linkReason (checkVertexLink 0 touching) ≡ just (earlyClosure 3)
sharedVertexHasTwoCycles = refl

otherVertexLocalLink : linkIsAccepted (checkVertexLink 4 touching) ≡ true
otherVertexLocalLink = refl

disjointLocal0 : linkIsAccepted (checkVertexLink 0 disjoint) ≡ true
disjointLocal0 = refl
disjointLocal7 : linkIsAccepted (checkVertexLink 7 disjoint) ≡ true
disjointLocal7 = refl

missing : linkReason (checkVertexLink 99 tetra) ≡ just absentVertex
missing = refl

openFace : linkReason (checkVertexLink 0 (chainTriangle 0 1 2 ∷ [])) ≡ just (shortLink 1)
openFace = refl

reverseDuplicate : linkReason (checkVertexLink 0
  (chainTriangle 0 1 2 ∷ chainTriangle 2 1 0 ∷ [])) ≡
  just (duplicateFace (chainTriangle 0 1 2))
reverseDuplicate = refl

degenerateRejected : linkReason (checkVertexLink 0 (chainTriangle 0 0 2 ∷ [])) ≡
  just (degenerateFace (chainTriangle 0 0 2))
degenerateRejected = refl

branchRejected : linkReason (checkVertexLink 0
  (chainTriangle 0 1 2 ∷ chainTriangle 0 1 3 ∷ chainTriangle 0 3 4 ∷ [])) ≡
  just (invalidDegree 1 0 2)
branchRejected = refl

reordered : linkIsAccepted (checkVertexLink 0
  (chainTriangle 1 2 3 ∷ chainTriangle 2 0 3 ∷
   chainTriangle 0 1 3 ∷ chainTriangle 0 2 1 ∷ [])) ≡ true
reordered = refl

oppositeOrientation : oppositeEdges 0 tetra ≡
  (chainEdge 2 1 ∷ chainEdge 1 3 ∷ chainEdge 3 2 ∷ [])
oppositeOrientation = refl
