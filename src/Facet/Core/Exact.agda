{-# OPTIONS --safe #-}

module Facet.Core.Exact where

open import Data.Nat.Base using (ℕ; zero; suc)
import Data.Nat.Base as Nat
open import Data.Integer.Base using (ℤ; +_; -[1+_]) renaming (-_ to -ℤ_)
import Data.Integer.Base as Int
open import Agda.Builtin.Bool using (Bool; true; false)
open import Agda.Builtin.Equality using (_≡_; refl)

-- den stores the predecessor of the positive denominator.
record Rat : Set where
  constructor _/_
  field
    num : ℤ
    den : ℕ

rat : ℤ → ℕ → Rat
rat n d = n / d

ratZero : Rat
ratZero = (+ 0) / 0

ratOne : Rat
ratOne = (+ 1) / 0

ratTwo : Rat
ratTwo = (+ 2) / 0

ratHalf : Rat
ratHalf = (+ 1) / 1

-- The product denominator is positive by construction, not a checked
-- partial operation with an impossible zero-denominator fallback.
denominatorProduct : ℕ → ℕ → ℕ
denominatorProduct a b = Nat._+_ b (Nat._*_ a (suc b))

denominatorProductCorrect : (a b : ℕ) →
  suc (denominatorProduct a b) ≡ Nat._*_ (suc a) (suc b)
denominatorProductCorrect a b = refl

infix 8 -ᵣ_
-ᵣ_ : Rat → Rat
-ᵣ (n / d) = (-ℤ n) / d

infixl 6 _+ᵣ_ _-ᵣ_
infixl 7 _*ᵣ_

_+ᵣ_ : Rat → Rat → Rat
(n₁ / d₁) +ᵣ (n₂ / d₂) =
  (Int._+_ (Int._*_ n₁ (+ (suc d₂))) (Int._*_ n₂ (+ (suc d₁)))) / denominatorProduct d₁ d₂

_-ᵣ_ : Rat → Rat → Rat
r₁ -ᵣ r₂ = r₁ +ᵣ (-ᵣ r₂)

_*ᵣ_ : Rat → Rat → Rat
(n₁ / d₁) *ᵣ (n₂ / d₂) =
  (Int._*_ n₁ n₂) / denominatorProduct d₁ d₂

isPositive : Rat → Bool
isPositive ((+ (suc n)) / d) = true
isPositive _ = false

isZero : Rat → Bool
isZero ((+ zero) / d) = true
isZero _ = false

isNegative : Rat → Bool
isNegative (-[1+ n ] / d) = true
isNegative _ = false

-- Equality of rational values is not structural equality of potentially
-- unreduced numerator/denominator pairs. Compare signed cross-products.
data RatOrder : Set where
  ratLess ratEqual ratGreater : RatOrder

orderBySign : ℤ → RatOrder
orderBySign (+ zero) = ratEqual
orderBySign (+ (suc n)) = ratGreater
orderBySign -[1+ n ] = ratLess

compareRat : Rat → Rat → RatOrder
compareRat (n₁ / d₁) (n₂ / d₂) =
  orderBySign (Int._+_ (Int._*_ n₁ (+ (suc d₂))) (-ℤ (Int._*_ n₂ (+ (suc d₁)))))

equivalentRat : Rat → Rat → Bool
equivalentRat a b with compareRat a b
... | ratEqual = true
... | _ = false

det2x2 : Rat → Rat → Rat → Rat → Rat
det2x2 a b c d = (a *ᵣ d) -ᵣ (b *ᵣ c)

det3x3 : Rat → Rat → Rat →
         Rat → Rat → Rat →
         Rat → Rat → Rat → Rat
det3x3 a b c d e f g h i =
  ((a *ᵣ det2x2 e f h i) -ᵣ (b *ᵣ det2x2 d f g i)) +ᵣ (c *ᵣ det2x2 d e g h)
