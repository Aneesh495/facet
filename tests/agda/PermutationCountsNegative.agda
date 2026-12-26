{-# OPTIONS --safe #-}

module PermutationCountsNegative where

open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.ChainSummary

falseOmittedClassCount : listCount (actualEdges (chainTriangle 0 1 2 ∷ [])) ≡
                         listCount (actualEdges [])
falseOmittedClassCount = refl
