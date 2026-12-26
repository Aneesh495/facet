{-# OPTIONS --safe #-}

module Facet.Topology.Cut where

open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (Maybe; just; nothing)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.GlobalLinks
open import Facet.Topology.Connectedness

-- Pure finite symbolic graph cut. All original edge occurrences must
-- have equal side labels; a single crossing edge invalidates a cut.
data ClosedCut (inside : Nat → Bool) : List ChainEdge → Set where
  closedEmpty : ClosedCut inside []
  closedEdge : {a b : Nat} {es : List ChainEdge} →
    inside a ≡ inside b → ClosedCut inside es →
    ClosedCut inside (chainEdge a b ∷ es)

boolEquality : (a b : Bool) → Maybe (a ≡ b)
boolEquality true true = just refl
boolEquality false false = just refl
boolEquality true false = nothing
boolEquality false true = nothing

checkClosedCut : (inside : Nat → Bool) (edges : List ChainEdge) →
  Maybe (ClosedCut inside edges)
checkClosedCut inside [] = just closedEmpty
checkClosedCut inside (chainEdge a b ∷ es) with boolEquality (inside a) (inside b)
... | nothing = nothing
... | just eq with checkClosedCut inside es
...   | nothing = nothing
...   | just rest = just (closedEdge eq rest)

edgeSameSide : {inside : Nat → Bool} {edges : List ChainEdge} {a b : Nat} →
  ClosedCut inside edges → EdgeOccurrence (chainEdge a b) edges →
  inside a ≡ inside b
edgeSameSide closedEmpty ()
edgeSameSide (closedEdge eq rest) edgeFirst = eq
edgeSameSide (closedEdge eq rest) (edgeRest occurrence) = edgeSameSide rest occurrence

reverseEq : {a b : Bool} → a ≡ b → b ≡ a
reverseEq refl = refl

chainEq : {a b c : Bool} → a ≡ b → b ≡ c → a ≡ c
chainEq refl q = q

-- Induct on an actual path witness, including edges traversed backwards.
-- Every reachable vertex lies on the root side of a closed cut.
pathInside : {inside : Nat → Bool} {edges : List ChainEdge} {root v : Nat} →
  ClosedCut inside edges → inside root ≡ true → Path edges root v →
  inside v ≡ true
pathInside cut rootHere rootPath = rootHere
pathInside cut rootHere (forwardPath p edge) =
  chainEq (reverseEq (edgeSameSide cut edge)) (pathInside cut rootHere p)
pathInside cut rootHere (backwardPath p edge) =
  chainEq (edgeSameSide cut edge) (pathInside cut rootHere p)

falseNotTrue : false ≡ true → Impossible
falseNotTrue ()

record SeparationCertificate (faces : List ChainTriangle) : Set where
  constructor separationCertificate
  field
    root target : Nat
    rootPresent : VertexMember root (faceLabels faces)
    targetPresent : VertexMember target (faceLabels faces)
    side : Nat → Bool
    insideRoot : side root ≡ true
    outsideTarget : side target ≡ false
    closed : ClosedCut side (chainBoundary faces)

-- No possible indexed path can connect the two actual input labels.
separationNoPath : {faces : List ChainTriangle} (cert : SeparationCertificate faces) →
  Path (chainBoundary faces)
       (SeparationCertificate.root cert) (SeparationCertificate.target cert) →
  Impossible
separationNoPath cert path =
  falseNotTrue (chainEq (reverseEq (SeparationCertificate.outsideTarget cert))
    (pathInside (SeparationCertificate.closed cert)
                (SeparationCertificate.insideRoot cert) path))

certifyCut : (faces : List ChainTriangle) (root target : Nat) →
  VertexMember root (faceLabels faces) → VertexMember target (faceLabels faces) →
  (inside : Nat → Bool) → Maybe (SeparationCertificate faces)
certifyCut faces root target rp tp inside with boolEquality (inside root) true
... | nothing = nothing
... | just rh with boolEquality (inside target) false
...   | nothing = nothing
...   | just th with checkClosedCut inside (chainBoundary faces)
...     | nothing = nothing
...     | just cc = just (separationCertificate root target rp tp inside rh th cc)

tableSide : {edges : List ChainEdge} {root : Nat} {vs : List Nat} →
  PathTable edges root vs → Nat → Bool
tableSide table v with lookupPath v table
... | just _ = true
... | nothing = false

data Connectivity (faces : List ChainTriangle) : Set where
  certifiedConnected : ConnectedCertificate faces → Connectivity faces
  certifiedSeparated : SeparationCertificate faces → Connectivity faces
  undetermined : ReachFailure → Connectivity faces

-- Search failure is not evidence of separation. Independently check
-- the candidate cut suggested by the bounded path table.
classifyTable : (fuel : Nat) (faces : List ChainTriangle) (root : Nat) →
  VertexMember root (faceLabels faces) →
  PathTable (chainBoundary faces) root (actualVertices faces) →
  Connectivity faces
classifyTable fuel faces root rp table with collectPaths fuel table
... | reached paths = certifiedConnected (connectedCertificate root rp paths)
... | notReached noRoot = undetermined noRoot
... | notReached (unreached v budget) with memberDecision v (faceLabels faces)
...   | noVertex _ = undetermined (unreached v budget)
...   | yesVertex member with certifyCut faces root v rp member (tableSide table)
...     | nothing = undetermined (unreached v budget)
...     | just cut = certifiedSeparated cut

classifyWithFuel : (fuel : Nat) (faces : List ChainTriangle) → Connectivity faces
classifyWithFuel fuel [] = undetermined noRoot
classifyWithFuel fuel (chainTriangle a b c ∷ rest) =
  classifyTable fuel (chainTriangle a b c ∷ rest) a memberFirst
    (explore fuel (initialTable (chainBoundary (chainTriangle a b c ∷ rest)) a
      (actualVertices (chainTriangle a b c ∷ rest))))

classifyConnectivity : (faces : List ChainTriangle) → Connectivity faces
classifyConnectivity faces = classifyWithFuel (countLabels (actualVertices faces)) faces

data OutcomeTag : Set where
  connectedTag separatedTag unknownTag : OutcomeTag

outcomeTag : {faces : List ChainTriangle} → Connectivity faces → OutcomeTag
outcomeTag (certifiedConnected _) = connectedTag
outcomeTag (certifiedSeparated _) = separatedTag
outcomeTag (undetermined _) = unknownTag

cutPresent : {faces : List ChainTriangle} → Maybe (SeparationCertificate faces) → Bool
cutPresent (just _) = true
cutPresent nothing = false
