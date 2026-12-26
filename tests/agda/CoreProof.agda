{-# OPTIONS --safe #-}

module CoreProof where

open import Data.Integer.Base using (+_)
open import Agda.Builtin.Bool using (true; false)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Core.Exact
open import Facet.Core.Vec3
open import Facet.Core.Mat3
open import Facet.Core.Predicates

halfPlusHalfPositive : isPositive (ratHalf +ᵣ ratHalf) ≡ true
halfPlusHalfPositive = refl

halfCancellation : isZero (ratHalf -ᵣ ratHalf) ≡ true
halfCancellation = refl

negativeHalf : isNegative (-ᵣ ratHalf) ≡ true
negativeHalf = refl

identityDet : detMat3 matIdentity ≡ ratOne
identityDet = refl

zeroDet : isZero (detMat3 matZero) ≡ true
zeroDet = refl

positiveBasis : classifyOrient3d vecZero vecX vecY vecZ ≡ OrientPositive
positiveBasis = refl

swappedBasis : classifyOrient3d vecZero vecY vecX vecZ ≡ OrientNegative
swappedBasis = refl

dependentBasis : classifyOrient3d vecZero vecX vecY vecX ≡ OrientCoplanar
dependentBasis = refl

halfNormPositive : isPositive (normSq (ratHalf *ᵥ vecX)) ≡ true
halfNormPositive = refl

collinearRepeat : isCollinear vecZero vecX vecX ≡ true
collinearRepeat = refl

independentBasis : isCollinear vecZero vecX vecY ≡ false
independentBasis = refl


-- Structural denominator positivity is proved for every pair, and the
-- concrete examples exercise equivalent unreduced representations.
denominatorProofExample : denominatorProduct 2 4 ≡ 14
denominatorProofExample = refl

halfPlusHalfEquivalent : equivalentRat (ratHalf +ᵣ ratHalf) ratOne ≡ true
halfPlusHalfEquivalent = refl

unreducedEquivalent : equivalentRat ratHalf (rat (+ 2) 3) ≡ true
unreducedEquivalent = refl

negativeCrossOrder : compareRat (-ᵣ ratHalf) (-ᵣ ratOne) ≡ ratGreater
negativeCrossOrder = refl

crossOrderUnequal : compareRat ratHalf (rat (+ 2) 2) ≡ ratLess
crossOrderUnequal = refl

productQuarter : equivalentRat (ratHalf *ᵣ ratHalf) (rat (+ 1) 3) ≡ true
productQuarter = refl

zeroRepresentation : equivalentRat (rat (+ 0) 19) ratZero ≡ true
zeroRepresentation = refl
