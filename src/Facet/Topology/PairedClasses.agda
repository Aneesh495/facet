{-# OPTIONS --safe #-}

module Facet.Topology.PairedClasses where

open import Agda.Builtin.Nat using (Nat; zero; suc; _+_)
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.List using (List; []; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence
open import Facet.Topology.GlobalLinks using (Impossible; yesVertex; noVertex)
open import Facet.Topology.Connectedness using (EdgeOccurrence; edgeFirst; edgeRest)
open import Facet.Topology.ChainSummary
open import Facet.Topology.EdgeClasses

-- Relate the Boolean vertex and directed-edge comparisons to propositional
-- equality on symbolic labels. No geometric assumptions enter these proofs.
sameVertexRefl : (a : Nat) → sameVertex a a ≡ true
sameVertexRefl zero = refl
sameVertexRefl (suc a) = sameVertexRefl a

sameVertexSound : (a b : Nat) → sameVertex a b ≡ true → a ≡ b
sameVertexSound zero zero p = refl
sameVertexSound zero (suc b) ()
sameVertexSound (suc a) zero ()
sameVertexSound (suc a) (suc b) p = mapEquality suc (sameVertexSound a b p)

trueFalse : true ≡ false → Impossible
trueFalse ()

notTrueFalse : (v : Bool) → (v ≡ true → Impossible) → v ≡ false
notTrueFalse true deny = absurd (deny refl)
notTrueFalse false deny = refl

bothLeft : (a b : Bool) → both a b ≡ true → a ≡ true
bothLeft false b ()
bothLeft true b p = refl

bothRight : (a b : Bool) → both a b ≡ true → b ≡ true
bothRight false b ()
bothRight true b p = p

directedSound : (a b c d : Nat) →
  both (sameVertex a c) (sameVertex b d) ≡ true →
  chainEdge a b ≡ chainEdge c d
directedSound a b c d p
  rewrite sameVertexSound a c (bothLeft (sameVertex a c) (sameVertex b d) p)
        | sameVertexSound b d (bothRight (sameVertex a c) (sameVertex b d) p) = refl

flagTrue : {e f : ChainEdge} → e ≡ f → edgeFlag e f ≡ true
flagTrue {e} refl with edgeEquality e e
... | yesVertex _ = refl
... | noVertex neq = absurd (neq refl)

flagFalse : {e f : ChainEdge} → (e ≡ f → Impossible) → edgeFlag e f ≡ false
flagFalse {e} {f} deny with edgeEquality e f
... | yesVertex p = absurd (deny p)
... | noVertex _ = refl

directedFlag : (a b c d : Nat) →
  edgeFlag (chainEdge a b) (chainEdge c d) ≡
  both (sameVertex a c) (sameVertex b d)
directedFlag a b c d with edgeEquality (chainEdge a b) (chainEdge c d)
... | yesVertex refl rewrite sameVertexRefl a | sameVertexRefl b = refl
... | noVertex neq = eqSym (notTrueFalse (both (sameVertex a c) (sameVertex b d))
  (λ p → neq (directedSound a b c d p)))

noReverse : {a b : Nat} → sameVertex a b ≡ false →
  chainEdge a b ≡ chainEdge b a → Impossible
noReverse {a} distinct refl = trueFalse (eqTrans (eqSym (sameVertexRefl a)) distinct)

noCanonical : {a b c d : Nat} →
  (chainEdge a b ≡ chainEdge c d → Impossible) →
  (chainEdge b a ≡ chainEdge c d → Impossible) →
  canonicalEdge (chainEdge a b) ≡ canonicalEdge (chainEdge c d) → Impossible
noCanonical {a} {b} {c} {d} fwd rev p
  with canonicalComplete (chainEdge a b) (chainEdge c d) p
... | sameOrdered = fwd refl
... | reversedOrder = rev refl

-- A nonloop unordered edge contributes one for either directed orientation,
-- never both. This identity is an exact per-occurrence statement.
normalizedIndicator : (a b c d : Nat) → sameVertex a b ≡ false →
  indicator (edgeFlag (canonicalEdge (chainEdge a b)) (canonicalEdge (chainEdge c d))) ≡
  indicator (edgeFlag (chainEdge a b) (chainEdge c d)) +
  indicator (edgeFlag (chainEdge b a) (chainEdge c d))
normalizedIndicator a b c d distinct
  with edgeEquality (chainEdge a b) (chainEdge c d)
     | edgeEquality (chainEdge b a) (chainEdge c d)
... | yesVertex fwd | yesVertex rev =
  absurd (noReverse distinct (eqTrans fwd (eqSym rev)))
... | yesVertex fwd | noVertex rev
  rewrite flagTrue (canonicalSound (transportOrientation sameOrdered fwd)) = refl
... | noVertex fwd | yesVertex rev
  rewrite flagTrue (canonicalSound (transportOrientation reversedOrder rev)) = refl
... | noVertex fwd | noVertex rev
  rewrite flagFalse (noCanonical fwd rev) = refl

normalizedMultiplicity : (a b : Nat) (es : List ChainEdge) →
  sameVertex a b ≡ false →
  edgeMultiplicity (canonicalEdge (chainEdge a b)) (normalizedEdges es) ≡
  directedMultiplicity a b es + directedMultiplicity b a es
normalizedMultiplicity a b [] distinct = refl
normalizedMultiplicity a b (chainEdge c d ∷ es) distinct
  rewrite normalizedIndicator a b c d distinct
        | directedFlag a b c d | directedFlag b a c d
        | normalizedMultiplicity a b es distinct =
    swapMiddle (indicator (both (sameVertex a c) (sameVertex b d)))
               (indicator (both (sameVertex b c) (sameVertex a d)))
               (directedMultiplicity a b es) (directedMultiplicity b a es)

-- Retrieve the actual witness of each occurrence; the universe stays fixed.
pairedClassTwo : {whole es : List ChainEdge} {a b : Nat} →
  PairedIncidence whole es → EdgeOccurrence (chainEdge a b) es →
  edgeMultiplicity (canonicalEdge (chainEdge a b)) (normalizedEdges whole) ≡ 2
pairedClassTwo pairedEmpty ()
pairedClassTwo {whole = whole} {a = a} {b = b}
  (pairedEdge distinct fwd rev tail) edgeFirst =
    eqTrans (normalizedMultiplicity a b whole distinct)
      (eqTrans (mapEquality (λ n → n + directedMultiplicity b a whole) fwd)
               (mapEquality (λ n → 1 + n) rev))
pairedClassTwo (pairedEdge distinct fwd rev tail) (edgeRest p) = pairedClassTwo tail p

-- Every actual canonical key has an original boundary occurrence. Its two
-- directed counts are supplied by PairedIncidence, not assumed from a list.
actualClassTwo : (faces : List ChainTriangle) {e : ChainEdge} →
  PairedIncidence (chainBoundary faces) (chainBoundary faces) →
  EdgeOccurrence e (actualEdges faces) →
  edgeMultiplicity e (normalizedEdges (chainBoundary faces)) ≡ 2
actualClassTwo faces paired p with actualEdgeSound faces p
... | originalEdge (chainEdge a b) present same =
  eqTrans (mapEquality (λ k → edgeMultiplicity k (normalizedEdges (chainBoundary faces)))
                        (eqSym same))
          (pairedClassTwo paired present)
