{-# OPTIONS --safe #-}

module IncidenceCardinalityNegative where
open import Agda.Builtin.Bool using (true)
open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence

-- Equal side counts do not create a dependent paired-incidence witness.
falseConverse : incidenceIsAccepted (closedEdgeWitness
  (chainTriangle 0 1 2 ∷ chainTriangle 0 1 2 ∷ [])) ≡ true
falseConverse = refl
