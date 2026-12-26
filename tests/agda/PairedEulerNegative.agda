{-# OPTIONS --safe #-}

module PairedEulerNegative where

open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.ChainSummary

-- Signed differences must not truncate a negative result.
falseTruncation : signedDifference 7 9 ≡ nonnegativeCount 0
falseTruncation = refl
