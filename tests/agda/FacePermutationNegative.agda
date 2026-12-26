{-# OPTIONS --safe #-}

module FacePermutationNegative where

open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence

-- Deleting a triangle is not a representation permutation.
falseOmission : directedMultiplicity 0 1 (chainBoundary (chainTriangle 0 1 2 ∷ [])) ≡
                directedMultiplicity 0 1 (chainBoundary [])
falseOmission = refl
