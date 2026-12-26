{-# OPTIONS --safe #-}

module Facet.Topology.PermutationCounts where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.GlobalLinks using
  (VertexMember; memberFirst; memberRest; UniqueVertices; emptyUnique;
   uniqueVertex; faceLabels; actualVertices; dedupUnique; dedupCoverage)
open import Facet.Topology.Connectedness using
  (EdgeOccurrence; edgeFirst; edgeRest; dedupSound)
open import Facet.Topology.ChainSummary
open import Facet.Topology.EdgeClasses
open import Facet.Topology.FacePermutation
open import Facet.Topology.PermutationIncidence

transportOccurrence : {e f : ChainEdge} {es : List ChainEdge} →
  e ≡ f → EdgeOccurrence e es → EdgeOccurrence f es
transportOccurrence refl p = p

-- Actual canonical class membership is preserved without comparing any
-- implementation-specific order of deduplicated keys.
classPermutation : {fs gs : List ChainTriangle} {e : ChainEdge} →
  FacePermutation fs gs → EdgeOccurrence e (actualEdges fs) →
  EdgeOccurrence e (actualEdges gs)
classPermutation {fs} {gs} p m with actualEdgeSound fs m
... | originalEdge e present same =
  transportOccurrence same
    (actualEdgeCoverage gs (permutationOccurrence p present))

sumClassOnes : (keys es : List ChainEdge) →
  ({e : ChainEdge} → EdgeOccurrence e keys → edgeMultiplicity e es ≡ 1) →
  sumClassCounts keys es ≡ listCount keys
sumClassOnes [] es each = refl
sumClassOnes (key ∷ keys) es each
  rewrite each edgeFirst | sumClassOnes keys es (λ p → each (edgeRest p)) = refl

-- Equal finite sets represented by unique occurrence lists have equal
-- cardinality. The proof counts every occurrence using actual membership.
equalUniqueCounts : {xs ys : List ChainEdge} →
  UniqueEdges xs → UniqueEdges ys →
  ({e : ChainEdge} → EdgeOccurrence e xs → EdgeOccurrence e ys) →
  ({e : ChainEdge} → EdgeOccurrence e ys → EdgeOccurrence e xs) →
  listCount xs ≡ listCount ys
equalUniqueCounts {xs} {ys} ux uy to from =
  eqTrans
    (eqSym (sumClassOnes xs ys (λ p → countUniqueMember uy (to p))))
    (sumCovered xs ys ux from)

edgeCountPermutation : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → listCount (actualEdges fs) ≡ listCount (actualEdges gs)
edgeCountPermutation {fs} {gs} p =
  equalUniqueCounts (actualEdgesUnique fs) (actualEdgesUnique gs)
    (classPermutation p) (classPermutation (reversePermutation p))

-- Every raw vertex occurrence is the source of an actual directed edge.
-- Use that exact edge occurrence to transport labels through face order.
record SourceOccurrence (fs : List ChainTriangle) (v : Nat) : Set where
  constructor sourceEdge
  field
    destination : Nat
    present : EdgeOccurrence (chainEdge v destination) (chainBoundary fs)

sourceWitness : (fs : List ChainTriangle) {v : Nat} →
  VertexMember v (faceLabels fs) → SourceOccurrence fs v
sourceWitness [] ()
sourceWitness (chainTriangle a b c ∷ fs) memberFirst = sourceEdge b edgeFirst
sourceWitness (chainTriangle a b c ∷ fs) (memberRest memberFirst) =
  sourceEdge c (edgeRest edgeFirst)
sourceWitness (chainTriangle a b c ∷ fs) (memberRest (memberRest memberFirst)) =
  sourceEdge a (edgeRest (edgeRest edgeFirst))
sourceWitness (chainTriangle a b c ∷ fs) (memberRest (memberRest (memberRest p)))
  with sourceWitness fs p
... | sourceEdge target present = sourceEdge target (edgeRest (edgeRest (edgeRest present)))

sourceMembership : (fs : List ChainTriangle) {a b : Nat} →
  EdgeOccurrence (chainEdge a b) (chainBoundary fs) →
  VertexMember a (faceLabels fs)
sourceMembership [] ()
sourceMembership (chainTriangle x y z ∷ fs) edgeFirst = memberFirst
sourceMembership (chainTriangle x y z ∷ fs) (edgeRest edgeFirst) =
  memberRest memberFirst
sourceMembership (chainTriangle x y z ∷ fs) (edgeRest (edgeRest edgeFirst)) =
  memberRest (memberRest memberFirst)
sourceMembership (chainTriangle x y z ∷ fs) (edgeRest (edgeRest (edgeRest p))) =
  memberRest (memberRest (memberRest (sourceMembership fs p)))

vertexPermutation : {fs gs : List ChainTriangle} {v : Nat} →
  FacePermutation fs gs → VertexMember v (actualVertices fs) →
  VertexMember v (actualVertices gs)
vertexPermutation {fs} {gs} p m with sourceWitness fs (dedupSound (faceLabels fs) m)
... | sourceEdge target present =
  dedupCoverage (faceLabels gs) (sourceMembership gs (permutationOccurrence p present))

-- Diagonal edges encode vertex identifiers injectively for the purpose of
-- finite-set counting only. They are not added to the chain boundary.
diagonal : List Nat → List ChainEdge
diagonal [] = []
diagonal (v ∷ vs) = chainEdge v v ∷ diagonal vs

diagonalLength : (vs : List Nat) → listCount (diagonal vs) ≡ listCount vs
diagonalLength [] = refl
diagonalLength (v ∷ vs) rewrite diagonalLength vs = refl

diagonalMember : {v : Nat} {vs : List Nat} →
  VertexMember v vs → EdgeOccurrence (chainEdge v v) (diagonal vs)
diagonalMember memberFirst = edgeFirst
diagonalMember (memberRest p) = edgeRest (diagonalMember p)

diagonalMemberBack : (vs : List Nat) {v : Nat} →
  EdgeOccurrence (chainEdge v v) (diagonal vs) → VertexMember v vs
diagonalMemberBack [] ()
diagonalMemberBack (v ∷ vs) edgeFirst = memberFirst
diagonalMemberBack (v ∷ vs) (edgeRest p) = memberRest (diagonalMemberBack vs p)

diagonalUnique : {vs : List Nat} → UniqueVertices vs → UniqueEdges (diagonal vs)
diagonalUnique emptyUnique = uniqueEmpty
diagonalUnique (uniqueVertex {v = v} {xs = vs} absent u) =
  uniqueCons (λ p → absent (diagonalMemberBack vs p)) (diagonalUnique u)

record DiagonalOccurrence (e : ChainEdge) (vs : List Nat) : Set where
  constructor diagonalOccurrence
  field
    label : Nat
    member : VertexMember label vs
    shape : e ≡ chainEdge label label

diagonalSound : (vs : List Nat) {e : ChainEdge} →
  EdgeOccurrence e (diagonal vs) → DiagonalOccurrence e vs
diagonalSound [] ()
diagonalSound (v ∷ vs) edgeFirst = diagonalOccurrence v memberFirst refl
diagonalSound (v ∷ vs) (edgeRest p) with diagonalSound vs p
... | diagonalOccurrence x m same =
  diagonalOccurrence x (memberRest m) same

diagonalMap : (xs ys : List Nat) →
  ({v : Nat} → VertexMember v xs → VertexMember v ys) →
  {e : ChainEdge} → EdgeOccurrence e (diagonal xs) → EdgeOccurrence e (diagonal ys)
diagonalMap xs ys to p with diagonalSound xs p
... | diagonalOccurrence v m same =
  transportOccurrence (eqSym same) (diagonalMember (to m))

vertexCountPermutation : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → listCount (actualVertices fs) ≡ listCount (actualVertices gs)
vertexCountPermutation {fs} {gs} p =
  eqTrans (eqSym (diagonalLength (actualVertices fs)))
    (eqTrans
      (equalUniqueCounts (diagonalUnique (dedupUnique (faceLabels fs)))
                         (diagonalUnique (dedupUnique (faceLabels gs)))
        (diagonalMap (actualVertices fs) (actualVertices gs) (vertexPermutation p))
        (diagonalMap (actualVertices gs) (actualVertices fs)
                     (vertexPermutation (reversePermutation p))))
      (diagonalLength (actualVertices gs)))

-- Complete count invariance, including rejected, duplicate, and degenerate
-- symbolic chains. No incidence assumption is needed for this result.
countsPermutation : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → counts fs ≡ counts gs
countsPermutation {fs} {gs} p
  rewrite vertexCountPermutation p | edgeCountPermutation p | faceCountPermutation p = refl

eulerFromCounts : ChainCounts → SignedCount
eulerFromCounts (chainCounts v e f) = signedDifference (v + f) e

eulerFromCountsAgrees : (fs : List ChainTriangle) → eulerFromCounts (counts fs) ≡ euler fs
eulerFromCountsAgrees fs with counts fs
... | chainCounts v e f = refl

eulerPermutation : {fs gs : List ChainTriangle} →
  FacePermutation fs gs → euler fs ≡ euler gs
eulerPermutation {fs} {gs} p =
  eqTrans (eqSym (eulerFromCountsAgrees fs))
    (eqTrans (mapEquality eulerFromCounts (countsPermutation p))
             (eulerFromCountsAgrees gs))
