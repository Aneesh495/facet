{-# OPTIONS --safe #-}

module Facet.Topology.VertexLink where

open import Agda.Builtin.Nat using (Nat; zero; suc)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Maybe using (Maybe; just; nothing)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence using (both)

-- Finite symbolic simplices only. No coordinates or physical validity.
notBool : Bool → Bool
notBool true = false
notBool false = true

either : Bool → Bool → Bool
either true _ = true
either false b = b

sameNatProof : (a b : Nat) → Maybe (a ≡ b)
sameNatProof zero zero = just refl
sameNatProof zero (suc b) = nothing
sameNatProof (suc a) zero = nothing
sameNatProof (suc a) (suc b) with sameNatProof a b
... | nothing = nothing
... | just refl = just refl

trueProof : (b : Bool) → Maybe (b ≡ true)
trueProof true = just refl
trueProof false = nothing

falseProof : (b : Bool) → Maybe (b ≡ false)
falseProof false = just refl
falseProof true = nothing

nondegenerate : ChainTriangle → Bool
nondegenerate (chainTriangle a b c) =
  both (notBool (sameVertex a b))
    (both (notBool (sameVertex b c)) (notBool (sameVertex c a)))

orderedTriple : Nat → Nat → Nat → Nat → Nat → Nat → Bool
orderedTriple a b c d e f =
  both (sameVertex a d) (both (sameVertex b e) (sameVertex c f))

-- The six permutations represent the same unordered symbolic face.
sameFace : ChainTriangle → ChainTriangle → Bool
sameFace (chainTriangle a b c) (chainTriangle d e f) =
  either (orderedTriple a b c d e f)
  (either (orderedTriple a b c d f e)
  (either (orderedTriple a b c e d f)
  (either (orderedTriple a b c e f d)
  (either (orderedTriple a b c f d e)
          (orderedTriple a b c f e d)))))

containsFace : ChainTriangle → List ChainTriangle → Bool
containsFace f [] = false
containsFace f (g ∷ rest) = either (sameFace f g) (containsFace f rest)

data DistinctFaces : List ChainTriangle → Set where
  noFaces : DistinctFaces []
  distinctFace : {f : ChainTriangle} {rest : List ChainTriangle} →
    nondegenerate f ≡ true →
    containsFace f rest ≡ false →
    DistinctFaces rest → DistinctFaces (f ∷ rest)

data LinkFailure : Set where
  degenerateFace : ChainTriangle → LinkFailure
  duplicateFace : ChainTriangle → LinkFailure
  absentVertex : LinkFailure
  shortLink : Nat → LinkFailure
  invalidDegree : Nat → Nat → Nat → LinkFailure
  earlyClosure : Nat → LinkFailure
  stuckLink : Nat → LinkFailure
  unclosedLink : Nat → Nat → LinkFailure
  exhaustedFuel : LinkFailure

data LinkResult (Witness : Set) : Set where
  linkAccepted : Witness → LinkResult Witness
  linkRejected : LinkFailure → LinkResult Witness

checkFaces : (faces : List ChainTriangle) → LinkResult (DistinctFaces faces)
checkFaces [] = linkAccepted noFaces
checkFaces (f ∷ rest) with trueProof (nondegenerate f)
... | nothing = linkRejected (degenerateFace f)
... | just good with falseProof (containsFace f rest)
...   | nothing = linkRejected (duplicateFace f)
...   | just unique with checkFaces rest
...     | linkRejected reason = linkRejected reason
...     | linkAccepted tail = linkAccepted (distinctFace good unique tail)

-- Opposite directed edge of each incident oriented face, in cyclic order.
oppositeEdges : Nat → List ChainTriangle → List ChainEdge
oppositeEdges v [] = []
oppositeEdges v (chainTriangle a b c ∷ rest) with sameVertex v a
... | true = chainEdge b c ∷ oppositeEdges v rest
... | false with sameVertex v b
...   | true = chainEdge c a ∷ oppositeEdges v rest
...   | false with sameVertex v c
...     | true = chainEdge a b ∷ oppositeEdges v rest
...     | false = oppositeEdges v rest

lengthEdges : List ChainEdge → Nat
lengthEdges [] = zero
lengthEdges (_ ∷ rest) = suc (lengthEdges rest)

one : Nat → Bool
one (suc zero) = true
one _ = false

unitDegree : Nat → List ChainEdge → Bool
unitDegree v whole =
  both (one (outgoingMultiplicity v whole)) (one (incomingMultiplicity v whole))

-- Every endpoint has exactly one incoming and one outgoing occurrence.
-- A closed walk alone could allow a repeated vertex (a figure-eight).
data LinkDegrees (whole : List ChainEdge) : List ChainEdge → Set where
  noDegrees : LinkDegrees whole []
  degreeEdge : {a b : Nat} {rest : List ChainEdge} →
    unitDegree a whole ≡ true →
    unitDegree b whole ≡ true →
    LinkDegrees whole rest → LinkDegrees whole (chainEdge a b ∷ rest)

checkDegrees : (whole edges : List ChainEdge) → LinkResult (LinkDegrees whole edges)
checkDegrees whole [] = linkAccepted noDegrees
checkDegrees whole (chainEdge a b ∷ rest) with trueProof (unitDegree a whole)
... | nothing = linkRejected
    (invalidDegree a (incomingMultiplicity a whole) (outgoingMultiplicity a whole))
... | just src with trueProof (unitDegree b whole)
...   | nothing = linkRejected
      (invalidDegree b (incomingMultiplicity b whole) (outgoingMultiplicity b whole))
...   | just dst with checkDegrees whole rest
...     | linkRejected reason = linkRejected reason
...     | linkAccepted tail = linkAccepted (degreeEdge src dst tail)

-- A removal witness: exactly one concrete occurrence with the requested
-- source was removed. All other list occurrences are retained in order.
data Pick (v : Nat) : List ChainEdge → Nat → List ChainEdge → Set where
  pickHere : {b : Nat} {rest : List ChainEdge} →
    Pick v (chainEdge v b ∷ rest) b rest
  pickLater : {e : ChainEdge} {rest : List ChainEdge}
              {b : Nat} {remaining : List ChainEdge} →
    Pick v rest b remaining → Pick v (e ∷ rest) b (e ∷ remaining)

record Selection (v : Nat) (edges : List ChainEdge) : Set where
  constructor selected
  field
    next : Nat
    remaining : List ChainEdge
    removed : Pick v edges next remaining

pick : (v : Nat) (edges : List ChainEdge) → Maybe (Selection v edges)
pick v [] = nothing
pick v (chainEdge a b ∷ rest) with sameNatProof v a
... | just refl = just (selected b rest pickHere)
... | nothing with pick v rest
...   | nothing = nothing
...   | just (selected next remaining evidence) =
        just (selected next (chainEdge a b ∷ remaining) (pickLater evidence))

-- Every step is indexed by the remaining input list and carries a Pick
-- proof. The only successful base case is no residual edges at the start.
data ClosedWalk (start : Nat) : Nat → List ChainEdge → Set where
  walkDone : ClosedWalk start start []
  walkStep : {current next : Nat} {edges remaining : List ChainEdge} →
    Pick current edges next remaining →
    ClosedWalk start next remaining → ClosedWalk start current edges

finish : (start current : Nat) → LinkResult (ClosedWalk start current [])
finish start current with sameNatProof start current
... | just refl = linkAccepted walkDone
... | nothing = linkRejected (unclosedLink start current)

-- Fuel is supplied from the actual list length. Start's initial edge is
-- removed by the caller so returning early to start means leftovers.
walk : (fuel start current : Nat) (edges : List ChainEdge) →
  LinkResult (ClosedWalk start current edges)
walk zero start current [] = finish start current
walk zero start current (_ ∷ _) = linkRejected exhaustedFuel
walk (suc fuel) start current [] = finish start current
walk (suc fuel) start current (e ∷ rest) with sameNatProof start current
... | just refl = linkRejected (earlyClosure (lengthEdges (e ∷ rest)))
... | nothing with pick current (e ∷ rest)
...   | nothing = linkRejected (stuckLink current)
...   | just (selected next remaining evidence) with walk fuel start next remaining
...     | linkRejected reason = linkRejected reason
...     | linkAccepted tail = linkAccepted (walkStep evidence tail)

data AtLeastThree : List ChainEdge → Set where
  threeEdges : {a b c : ChainEdge} {rest : List ChainEdge} →
    AtLeastThree (a ∷ b ∷ c ∷ rest)

record LinkCycle (edges : List ChainEdge) : Set where
  constructor linkCycle
  field
    minimum : AtLeastThree edges
    degrees : LinkDegrees edges edges
    startVertex : Nat
    covers : ClosedWalk startVertex startVertex edges

checkCycle : (edges : List ChainEdge) → LinkResult (LinkCycle edges)
checkCycle [] = linkRejected absentVertex
checkCycle (_ ∷ []) = linkRejected (shortLink 1)
checkCycle (_ ∷ _ ∷ []) = linkRejected (shortLink 2)
checkCycle (chainEdge a b ∷ c ∷ d ∷ rest)
  with checkDegrees (chainEdge a b ∷ c ∷ d ∷ rest)
                    (chainEdge a b ∷ c ∷ d ∷ rest)
... | linkRejected reason = linkRejected reason
... | linkAccepted degrees with walk (lengthEdges (c ∷ d ∷ rest)) a b (c ∷ d ∷ rest)
...   | linkRejected reason = linkRejected reason
...   | linkAccepted tail =
        linkAccepted (linkCycle threeEdges degrees a (walkStep pickHere tail))

record VertexLinkCertificate (v : Nat) (faces : List ChainTriangle) : Set where
  constructor vertexLink
  field
    validFaces : DistinctFaces faces
    cycle : LinkCycle (oppositeEdges v faces)

checkVertexLink : (v : Nat) (faces : List ChainTriangle) →
  LinkResult (VertexLinkCertificate v faces)
checkVertexLink v faces with checkFaces faces
... | linkRejected reason = linkRejected reason
... | linkAccepted valid with checkCycle (oppositeEdges v faces)
...   | linkRejected reason = linkRejected reason
...   | linkAccepted cycle = linkAccepted (vertexLink valid cycle)

linkIsAccepted : {W : Set} → LinkResult W → Bool
linkIsAccepted (linkAccepted _) = true
linkIsAccepted (linkRejected _) = false

linkReason : {W : Set} → LinkResult W → Maybe LinkFailure
linkReason (linkAccepted _) = nothing
linkReason (linkRejected reason) = just reason
