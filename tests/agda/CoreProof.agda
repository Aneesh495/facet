{-# OPTIONS --safe #-}

module CoreProof where

open import Data.Integer using (+_)
open import Data.Bool using (true; false)
open import Relation.Binary.PropositionalEquality using (_≡_; refl)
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
