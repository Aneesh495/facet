{-# OPTIONS --safe #-}

module Facet.Topology.Connectedness where

open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (Maybe; just; nothing)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.GlobalLinks

-- Abstract graph labels and explicit edge occurrences, not coordinates.
insertSound : (v : Nat) {x : Nat} {xs : List Nat} →
  VertexMember x (insertVertex v xs) → VertexMember x (v ∷ xs)
insertSound v {xs = xs} p with memberDecision v xs
... | yesVertex _ = memberRest p
... | noVertex _ = p

dedupSound : (xs : List Nat) {v : Nat} →
  VertexMember v (dedupVertices xs) → VertexMember v xs
dedupSound [] ()
dedupSound (x ∷ xs) p with insertSound x {xs = dedupVertices xs} p
... | memberFirst = memberFirst
... | memberRest q = memberRest (dedupSound xs q)

data EdgeOccurrence (e : ChainEdge) : List ChainEdge → Set where
  edgeFirst : {es : List ChainEdge} → EdgeOccurrence e (e ∷ es)
  edgeRest : {f : ChainEdge} {es : List ChainEdge} →
    EdgeOccurrence e es → EdgeOccurrence e (f ∷ es)

data Path (edges : List ChainEdge) (root : Nat) : Nat → Set where
  rootPath : Path edges root root
  forwardPath : {a b : Nat} → Path edges root a →
    EdgeOccurrence (chainEdge a b) edges → Path edges root b
  backwardPath : {a b : Nat} → Path edges root b →
    EdgeOccurrence (chainEdge a b) edges → Path edges root a

-- Each table row contains either a witnessed path or an unknown result.
data PathTable (edges : List ChainEdge) (root : Nat) : List Nat → Set where
  noPaths : PathTable edges root []
  pathRow : {v : Nat} {vs : List Nat} → Maybe (Path edges root v) →
    PathTable edges root vs → PathTable edges root (v ∷ vs)

initialTable : (edges : List ChainEdge) (root : Nat) (vs : List Nat) →
  PathTable edges root vs
initialTable edges root [] = noPaths
initialTable edges root (v ∷ vs) with natDecision root v
... | yesVertex refl = pathRow (just rootPath) (initialTable edges root vs)
... | noVertex _ = pathRow nothing (initialTable edges root vs)

lookupPath : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  (v : Nat) → PathTable edges root vs → Maybe (Path edges root v)
lookupPath v noPaths = nothing
lookupPath v (pathRow {v = x} p tail) with natDecision v x
... | yesVertex refl = p
... | noVertex _ = lookupPath v tail

-- Scan in input order. The embedding witnesses that any chosen edge really
-- occurs in the original edge sequence, including duplicates.
tryEdge : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  (v a b : Nat) → EdgeOccurrence (chainEdge a b) edges →
  PathTable edges root vs → Maybe (Path edges root v)
tryEdge v a b e table with natDecision v a
... | yesVertex refl with lookupPath b table
...   | just p = just (backwardPath p e)
...   | nothing = nothing
tryEdge v a b e table | noVertex _ with natDecision v b
... | yesVertex refl with lookupPath a table
...   | just p = just (forwardPath p e)
...   | nothing = nothing
tryEdge v a b e table | noVertex _ | noVertex _ = nothing

scanEdges : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  (v : Nat) (remaining : List ChainEdge) →
  ({e : ChainEdge} → EdgeOccurrence e remaining → EdgeOccurrence e edges) →
  PathTable edges root vs → Maybe (Path edges root v)
scanEdges v [] lift table = nothing
scanEdges v (chainEdge a b ∷ es) lift table with tryEdge v a b (lift edgeFirst) table
... | just p = just p
... | nothing = scanEdges v es (λ q → lift (edgeRest q)) table

extendPath : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  (v : Nat) → PathTable edges root vs → Maybe (Path edges root v)
extendPath {edges = edges} v table with lookupPath v table
... | just p = just p
... | nothing = scanEdges v edges (λ q → q) table

expandTable : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  (labels : List Nat) → PathTable edges root vs → PathTable edges root labels
expandTable [] table = noPaths
expandTable (v ∷ rest) table = pathRow (extendPath v table) (expandTable rest table)

-- Each round extends only paths from the previous round. Known paths are
-- retained; fuel bounds the search independently of the numeric labels.
explore : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  Nat → PathTable edges root vs → PathTable edges root vs
explore zero table = table
explore {vs = vs} (suc fuel) table = explore fuel (expandTable vs table)

countLabels : List Nat → Nat
countLabels [] = zero
countLabels (_ ∷ xs) = suc (countLabels xs)

data AllPaths (edges : List ChainEdge) (root : Nat) : List Nat → Set where
  allDone : AllPaths edges root []
  allNext : {v : Nat} {vs : List Nat} → Path edges root v →
    AllPaths edges root vs → AllPaths edges root (v ∷ vs)

data ReachFailure : Set where
  noRoot : ReachFailure
  unreached : Nat → Nat → ReachFailure

data ReachResult (W : Set) : Set where
  reached : W → ReachResult W
  notReached : ReachFailure → ReachResult W

collectPaths : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  Nat → PathTable edges root vs → ReachResult (AllPaths edges root vs)
collectPaths fuel noPaths = reached allDone
collectPaths fuel (pathRow {v = v} nothing tail) = notReached (unreached v fuel)
collectPaths fuel (pathRow (just p) tail) with collectPaths fuel tail
... | notReached reason = notReached reason
... | reached ps = reached (allNext p ps)

record ConnectedCertificate (faces : List ChainTriangle) : Set where
  constructor connectedCertificate
  field
    root : Nat
    rootPresent : VertexMember root (faceLabels faces)
    paths : AllPaths (chainBoundary faces) root (actualVertices faces)

checkReachWithFuel : (fuel : Nat) (faces : List ChainTriangle) →
  ReachResult (ConnectedCertificate faces)
checkReachWithFuel fuel [] = notReached noRoot
checkReachWithFuel fuel (chainTriangle a b c ∷ rest)
  with collectPaths fuel (explore fuel (initialTable
    (chainBoundary (chainTriangle a b c ∷ rest)) a
    (actualVertices (chainTriangle a b c ∷ rest))))
... | notReached reason = notReached reason
... | reached ps = reached (connectedCertificate a memberFirst ps)

checkConnected : (faces : List ChainTriangle) → ReachResult (ConnectedCertificate faces)
checkConnected faces = checkReachWithFuel (countLabels (actualVertices faces)) faces

pathAt : {edges : List ChainEdge} {root v : Nat} {vs : List Nat} →
  AllPaths edges root vs → VertexMember v vs → Path edges root v
pathAt allDone ()
pathAt (allNext p ps) memberFirst = p
pathAt (allNext p ps) (memberRest m) = pathAt ps m

connectedAt : {faces : List ChainTriangle} (cert : ConnectedCertificate faces)
  {v : Nat} → VertexMember v (faceLabels faces) →
  Path (chainBoundary faces) (ConnectedCertificate.root cert) v
connectedAt {faces} cert m =
  pathAt (ConnectedCertificate.paths cert) (dedupCoverage (faceLabels faces) m)

reachAccepted : {W : Set} → ReachResult W → Bool
reachAccepted (reached _) = true
reachAccepted (notReached _) = false

reachReason : {W : Set} → ReachResult W → Maybe ReachFailure
reachReason (reached _) = nothing
reachReason (notReached reason) = just reason
