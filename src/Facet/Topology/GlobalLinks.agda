{-# OPTIONS --safe #-}

module Facet.Topology.GlobalLinks where

open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (Maybe; just; nothing)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.VertexLink

-- Pure finite symbolic graph mathematics; no geometric interpretation.
pickLength : {v b : Nat} {edges remaining : List ChainEdge} →
  Pick v edges b remaining →
  lengthEdges edges ≡ suc (lengthEdges remaining)
pickLength pickHere = refl
pickLength (pickLater p) rewrite pickLength p = refl

walkCount : {start current : Nat} {edges : List ChainEdge} →
  ClosedWalk start current edges → Nat
walkCount walkDone = zero
walkCount (walkStep p tail) = suc (walkCount tail)

walkLength : {start current : Nat} {edges : List ChainEdge}
             (w : ClosedWalk start current edges) →
  walkCount w ≡ lengthEdges edges
walkLength walkDone = refl
walkLength (walkStep p tail) rewrite walkLength tail | pickLength p = refl

data Impossible : Set where

data VertexDecision (P : Set) : Set where
  yesVertex : P → VertexDecision P
  noVertex : (P → Impossible) → VertexDecision P

natDecision : (a b : Nat) → VertexDecision (a ≡ b)
natDecision zero zero = yesVertex refl
natDecision zero (suc b) = noVertex (λ ())
natDecision (suc a) zero = noVertex (λ ())
natDecision (suc a) (suc b) with natDecision a b
... | yesVertex refl = yesVertex refl
... | noVertex neq = noVertex (λ { refl → neq refl })

data VertexMember (v : Nat) : List Nat → Set where
  memberFirst : {rest : List Nat} → VertexMember v (v ∷ rest)
  memberRest : {x : Nat} {rest : List Nat} →
    VertexMember v rest → VertexMember v (x ∷ rest)

memberDecision : (v : Nat) (xs : List Nat) → VertexDecision (VertexMember v xs)
memberDecision v [] = noVertex (λ ())
memberDecision v (x ∷ xs) with natDecision v x
... | yesVertex refl = yesVertex memberFirst
... | noVertex neq with memberDecision v xs
...   | yesVertex member = yesVertex (memberRest member)
...   | noVertex absent = noVertex (λ { memberFirst → neq refl ;
                                        (memberRest p) → absent p })

data UniqueVertices : List Nat → Set where
  emptyUnique : UniqueVertices []
  uniqueVertex : {v : Nat} {xs : List Nat} →
    (VertexMember v xs → Impossible) → UniqueVertices xs →
    UniqueVertices (v ∷ xs)

insertVertex : Nat → List Nat → List Nat
insertVertex v xs with memberDecision v xs
... | yesVertex _ = xs
... | noVertex _ = v ∷ xs

insertContains : (v : Nat) (xs : List Nat) → VertexMember v (insertVertex v xs)
insertContains v xs with memberDecision v xs
... | yesVertex member = member
... | noVertex absent = memberFirst

insertPreserves : (v : Nat) {x : Nat} {xs : List Nat} →
  VertexMember x xs → VertexMember x (insertVertex v xs)
insertPreserves v {xs = xs} p with memberDecision v xs
... | yesVertex _ = p
... | noVertex _ = memberRest p

insertUnique : (v : Nat) {xs : List Nat} →
  UniqueVertices xs → UniqueVertices (insertVertex v xs)
insertUnique v {xs} unique with memberDecision v xs
... | yesVertex _ = unique
... | noVertex absent = uniqueVertex absent unique

dedupVertices : List Nat → List Nat
dedupVertices [] = []
dedupVertices (v ∷ xs) = insertVertex v (dedupVertices xs)

dedupUnique : (xs : List Nat) → UniqueVertices (dedupVertices xs)
dedupUnique [] = emptyUnique
dedupUnique (v ∷ xs) = insertUnique v (dedupUnique xs)

dedupCoverage : (xs : List Nat) {v : Nat} →
  VertexMember v xs → VertexMember v (dedupVertices xs)
dedupCoverage [] ()
dedupCoverage (x ∷ xs) memberFirst = insertContains x (dedupVertices xs)
dedupCoverage (x ∷ xs) (memberRest p) =
  insertPreserves x (dedupCoverage xs p)

-- Every occurrence in the input is retained in this raw vertex list.
faceLabels : List ChainTriangle → List Nat
faceLabels [] = []
faceLabels (chainTriangle a b c ∷ rest) = a ∷ b ∷ c ∷ faceLabels rest

actualVertices : List ChainTriangle → List Nat
actualVertices faces = dedupVertices (faceLabels faces)

data NonemptyFaces : List ChainTriangle → Set where
  someFaces : {face : ChainTriangle} {rest : List ChainTriangle} →
    NonemptyFaces (face ∷ rest)

-- Each cycle is indexed by its exact vertex and the same original face list.
data AllVertexLinks (faces : List ChainTriangle) : List Nat → Set where
  noVertexLinks : AllVertexLinks faces []
  oneVertexLink : {v : Nat} {rest : List Nat} →
    LinkCycle (oppositeEdges v faces) → AllVertexLinks faces rest →
    AllVertexLinks faces (v ∷ rest)

data GlobalFailure : Set where
  emptyInput : GlobalFailure
  invalidFaceList : LinkFailure → GlobalFailure
  failedVertex : Nat → LinkFailure → GlobalFailure

data GlobalResult (W : Set) : Set where
  globalAccepted : W → GlobalResult W
  globalRejected : GlobalFailure → GlobalResult W

checkAllLinks : (faces : List ChainTriangle) (vertices : List Nat) →
  GlobalResult (AllVertexLinks faces vertices)
checkAllLinks faces [] = globalAccepted noVertexLinks
checkAllLinks faces (v ∷ rest) with checkCycle (oppositeEdges v faces)
... | linkRejected reason = globalRejected (failedVertex v reason)
... | linkAccepted cycle with checkAllLinks faces rest
...   | globalRejected reason = globalRejected reason
...   | globalAccepted tail = globalAccepted (oneVertexLink cycle tail)

record GlobalLinkCertificate (faces : List ChainTriangle) : Set where
  constructor globalCertificate
  field
    nonempty : NonemptyFaces faces
    distinctFaces : DistinctFaces faces
    uniqueLabels : UniqueVertices (actualVertices faces)
    links : AllVertexLinks faces (actualVertices faces)

-- The public certificate cannot be created by checking a caller-provided
-- subset of labels. Validate faces once, then cover the deduplicated raw list.
checkGlobalLinks : (faces : List ChainTriangle) →
  GlobalResult (GlobalLinkCertificate faces)
checkGlobalLinks [] = globalRejected emptyInput
checkGlobalLinks (face ∷ rest) with checkFaces (face ∷ rest)
... | linkRejected reason = globalRejected (invalidFaceList reason)
... | linkAccepted valid with checkAllLinks (face ∷ rest) (actualVertices (face ∷ rest))
...   | globalRejected reason = globalRejected reason
...   | globalAccepted links =
      globalAccepted (globalCertificate someFaces valid
        (dedupUnique (faceLabels (face ∷ rest))) links)

linkAt : {faces : List ChainTriangle} {vertices : List Nat} {v : Nat} →
  AllVertexLinks faces vertices → VertexMember v vertices →
  LinkCycle (oppositeEdges v faces)
linkAt noVertexLinks ()
linkAt (oneVertexLink cycle tail) memberFirst = cycle
linkAt (oneVertexLink cycle tail) (memberRest member) = linkAt tail member

-- The certificate yields a local cycle for every identifier in the raw
-- face list, not merely for a selected test vertex.
certificateAt : {faces : List ChainTriangle} (cert : GlobalLinkCertificate faces)
                {v : Nat} → VertexMember v (faceLabels faces) →
  LinkCycle (oppositeEdges v faces)
certificateAt {faces} cert member =
  linkAt (GlobalLinkCertificate.links cert) (dedupCoverage (faceLabels faces) member)

globalIsAccepted : {W : Set} → GlobalResult W → Bool
globalIsAccepted (globalAccepted _) = true
globalIsAccepted (globalRejected _) = false

globalReason : {W : Set} → GlobalResult W → Maybe GlobalFailure
globalReason (globalAccepted _) = nothing
globalReason (globalRejected reason) = just reason
