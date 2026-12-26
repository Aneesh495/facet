{-# OPTIONS --safe #-}

module CoreNegative where

open import Relation.Binary.PropositionalEquality using (_≡_; refl)
open import Facet.Core.Vec3
open import Facet.Core.Predicates

falseOrientation : classifyOrient3d vecZero vecX vecY vecZ ≡ OrientNegative
falseOrientation = refl
