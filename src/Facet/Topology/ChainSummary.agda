{-# OPTIONS --safe #-}

module Facet.Topology.ChainSummary where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_; _*_)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.GlobalLinks
open import Facet.Topology.Connectedness
open import Facet.Topology.Cut

-- Symbolic label pairs only; no embedding or geometry.
lowLabel : Nat → Nat → Nat
lowLabel zero b = zero
lowLabel (suc a) zero = zero
lowLabel (suc a) (suc b) = suc (lowLabel a b)

highLabel : Nat → Nat → Nat
highLabel zero b = b
highLabel (suc a) zero = suc a
highLabel (suc a) (suc b) = suc (highLabel a b)

lowSymmetric : (a b : Nat) → lowLabel a b ≡ lowLabel b a
lowSymmetric zero zero = refl
lowSymmetric zero (suc b) = refl
lowSymmetric (suc a) zero = refl
lowSymmetric (suc a) (suc b) rewrite lowSymmetric a b = refl

highSymmetric : (a b : Nat) → highLabel a b ≡ highLabel b a
highSymmetric zero zero = refl
highSymmetric zero (suc b) = refl
highSymmetric (suc a) zero = refl
highSymmetric (suc a) (suc b) rewrite highSymmetric a b = refl

canonicalEdge : ChainEdge → ChainEdge
canonicalEdge (chainEdge a b) = chainEdge (lowLabel a b) (highLabel a b)

orientationIndependent : (a b : Nat) →
  canonicalEdge (chainEdge a b) ≡ canonicalEdge (chainEdge b a)
orientationIndependent a b rewrite lowSymmetric a b | highSymmetric a b = refl

edgeEquality : (e f : ChainEdge) → VertexDecision (e ≡ f)
edgeEquality (chainEdge a b) (chainEdge c d) with natDecision a c
... | noVertex neq = noVertex (λ { refl → neq refl })
... | yesVertex refl with natDecision b d
...   | noVertex neq = noVertex (λ { refl → neq refl })
...   | yesVertex refl = yesVertex refl

occurrenceDecision : (e : ChainEdge) (es : List ChainEdge) →
  VertexDecision (EdgeOccurrence e es)
occurrenceDecision e [] = noVertex (λ ())
occurrenceDecision e (f ∷ es) with edgeEquality e f
... | yesVertex refl = yesVertex edgeFirst
... | noVertex neq with occurrenceDecision e es
...   | yesVertex p = yesVertex (edgeRest p)
...   | noVertex absent = noVertex (λ { edgeFirst → neq refl ;
                                      (edgeRest p) → absent p })

data UniqueEdges : List ChainEdge → Set where
  uniqueEmpty : UniqueEdges []
  uniqueCons : {e : ChainEdge} {es : List ChainEdge} →
    (EdgeOccurrence e es → Impossible) → UniqueEdges es →
    UniqueEdges (e ∷ es)

insertEdge : ChainEdge → List ChainEdge → List ChainEdge
insertEdge e es with occurrenceDecision e es
... | yesVertex _ = es
... | noVertex _ = e ∷ es

insertEdgeContains : (e : ChainEdge) (es : List ChainEdge) →
  EdgeOccurrence e (insertEdge e es)
insertEdgeContains e es with occurrenceDecision e es
... | yesVertex p = p
... | noVertex _ = edgeFirst

insertEdgePreserves : (e : ChainEdge) {f : ChainEdge} {es : List ChainEdge} →
  EdgeOccurrence f es → EdgeOccurrence f (insertEdge e es)
insertEdgePreserves e {es = es} p with occurrenceDecision e es
... | yesVertex _ = p
... | noVertex _ = edgeRest p

insertEdgeSound : (e : ChainEdge) {f : ChainEdge} {es : List ChainEdge} →
  EdgeOccurrence f (insertEdge e es) → EdgeOccurrence f (e ∷ es)
insertEdgeSound e {es = es} p with occurrenceDecision e es
... | yesVertex _ = edgeRest p
... | noVertex _ = p

insertEdgeUnique : (e : ChainEdge) {es : List ChainEdge} →
  UniqueEdges es → UniqueEdges (insertEdge e es)
insertEdgeUnique e {es} u with occurrenceDecision e es
... | yesVertex _ = u
... | noVertex absent = uniqueCons absent u

dedupEdges : List ChainEdge → List ChainEdge
dedupEdges [] = []
dedupEdges (e ∷ es) = insertEdge e (dedupEdges es)

dedupEdgesUnique : (es : List ChainEdge) → UniqueEdges (dedupEdges es)
dedupEdgesUnique [] = uniqueEmpty
dedupEdgesUnique (e ∷ es) = insertEdgeUnique e (dedupEdgesUnique es)

dedupEdgesCoverage : (es : List ChainEdge) {e : ChainEdge} →
  EdgeOccurrence e es → EdgeOccurrence e (dedupEdges es)
dedupEdgesCoverage [] ()
dedupEdgesCoverage (e ∷ es) edgeFirst = insertEdgeContains e (dedupEdges es)
dedupEdgesCoverage (e ∷ es) (edgeRest p) =
  insertEdgePreserves e (dedupEdgesCoverage es p)

dedupEdgesSound : (es : List ChainEdge) {e : ChainEdge} →
  EdgeOccurrence e (dedupEdges es) → EdgeOccurrence e es
dedupEdgesSound [] ()
dedupEdgesSound (e ∷ es) p with insertEdgeSound e {es = dedupEdges es} p
... | edgeFirst = edgeFirst
... | edgeRest q = edgeRest (dedupEdgesSound es q)

normalizedEdges : List ChainEdge → List ChainEdge
normalizedEdges [] = []
normalizedEdges (e ∷ es) = canonicalEdge e ∷ normalizedEdges es

normalizeOccurrence : {e : ChainEdge} {es : List ChainEdge} →
  EdgeOccurrence e es → EdgeOccurrence (canonicalEdge e) (normalizedEdges es)
normalizeOccurrence edgeFirst = edgeFirst
normalizeOccurrence (edgeRest p) = edgeRest (normalizeOccurrence p)

record OriginalEdge (e : ChainEdge) (es : List ChainEdge) : Set where
  constructor originalEdge
  field
    original : ChainEdge
    present : EdgeOccurrence original es
    normalized : canonicalEdge original ≡ e

normalizedSound : (es : List ChainEdge) {e : ChainEdge} →
  EdgeOccurrence e (normalizedEdges es) → OriginalEdge e es
normalizedSound [] ()
normalizedSound (e ∷ es) edgeFirst = originalEdge e edgeFirst refl
normalizedSound (e ∷ es) (edgeRest p) with normalizedSound es p
... | originalEdge f present same = originalEdge f (edgeRest present) same

actualEdges : List ChainTriangle → List ChainEdge
actualEdges faces = dedupEdges (normalizedEdges (chainBoundary faces))

actualEdgesUnique : (faces : List ChainTriangle) → UniqueEdges (actualEdges faces)
actualEdgesUnique faces = dedupEdgesUnique (normalizedEdges (chainBoundary faces))

actualEdgeCoverage : (faces : List ChainTriangle) {e : ChainEdge} →
  EdgeOccurrence e (chainBoundary faces) →
  EdgeOccurrence (canonicalEdge e) (actualEdges faces)
actualEdgeCoverage faces p =
  dedupEdgesCoverage (normalizedEdges (chainBoundary faces)) (normalizeOccurrence p)

actualEdgeSound : (faces : List ChainTriangle) {e : ChainEdge} →
  EdgeOccurrence e (actualEdges faces) → OriginalEdge e (chainBoundary faces)
actualEdgeSound faces p = normalizedSound (chainBoundary faces)
  (dedupEdgesSound (normalizedEdges (chainBoundary faces)) p)

listCount : {A : Set} → List A → Nat
listCount [] = zero
listCount (_ ∷ xs) = suc (listCount xs)

record ChainCounts : Set where
  constructor chainCounts
  field
    vertices edges faces : Nat

counts : List ChainTriangle → ChainCounts
counts faces = chainCounts (listCount (actualVertices faces))
                         (listCount (actualEdges faces))
                         (listCount faces)

-- Signed arithmetic is kept separate from validity. Repeated face
-- occurrences count individually, even for rejected face lists.
data SignedCount : Set where
  nonnegativeCount : Nat → SignedCount
  negativeCount : Nat → SignedCount

signedDifference : Nat → Nat → SignedCount
signedDifference zero zero = nonnegativeCount zero
signedDifference (suc a) zero = nonnegativeCount (suc a)
signedDifference zero (suc b) = negativeCount (suc b)
signedDifference (suc a) (suc b) = signedDifference a b

euler : List ChainTriangle → SignedCount
euler faces with counts faces
... | chainCounts v e f = signedDifference (v + f) e

faceSideCount : List ChainTriangle → Nat
faceSideCount faces = 3 * ChainCounts.faces (counts faces)

edgeSideCount : List ChainTriangle → Nat
edgeSideCount faces = 2 * ChainCounts.edges (counts faces)

-- The equality is checked for the exact computed input counts. No general
-- incidence-to-arithmetic theorem or topology classification is assumed.
record CombinedCertificate (faces : List ChainTriangle) : Set where
  constructor combinedCertificate
  field
    paired : PairedIncidence (chainBoundary faces) (chainBoundary faces)
    allLinks : GlobalLinkCertificate faces
    connected : ConnectedCertificate faces
    checkedSideEquality : faceSideCount faces ≡ edgeSideCount faces

data CombinedResult (faces : List ChainTriangle) : Set where
  combinedAccepted : CombinedCertificate faces → CombinedResult faces
  rejectedIncidence : IncidenceFailure → CombinedResult faces
  rejectedLinks : GlobalFailure → CombinedResult faces
  combinedSeparated : SeparationCertificate faces → CombinedResult faces
  combinedUnknown : ReachFailure → CombinedResult faces
  rejectedCounts : (faceSideCount faces ≡ edgeSideCount faces → Impossible) →
    CombinedResult faces

checkCombinedWithFuel : (fuel : Nat) (faces : List ChainTriangle) → CombinedResult faces
checkCombinedWithFuel fuel faces with closedEdgeWitness faces
... | incidenceRejected reason = rejectedIncidence reason
... | incidenceAccepted paired with checkGlobalLinks faces
...   | globalRejected reason = rejectedLinks reason
...   | globalAccepted links with classifyWithFuel fuel faces
...     | certifiedSeparated cert = combinedSeparated cert
...     | undetermined reason = combinedUnknown reason
...     | certifiedConnected connected with natDecision (faceSideCount faces) (edgeSideCount faces)
...       | noVertex neq = rejectedCounts neq
...       | yesVertex eq = combinedAccepted (combinedCertificate paired links connected eq)

checkCombined : (faces : List ChainTriangle) → CombinedResult faces
checkCombined faces = checkCombinedWithFuel (listCount (actualVertices faces)) faces

data CombinedTag : Set where
  acceptedTag incidenceTag linksTag separatedChainTag unknownChainTag countsTag : CombinedTag

combinedTag : {faces : List ChainTriangle} → CombinedResult faces → CombinedTag
combinedTag (combinedAccepted _) = acceptedTag
combinedTag (rejectedIncidence _) = incidenceTag
combinedTag (rejectedLinks _) = linksTag
combinedTag (combinedSeparated _) = separatedChainTag
combinedTag (combinedUnknown _) = unknownChainTag
combinedTag (rejectedCounts _) = countsTag
