{-# OPTIONS --safe #-}

module CoreOrderNegative where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Core.Exact

falseEqual : compareRat ratHalf ratOne ≡ ratEqual
falseEqual = refl
