{-# OPTIONS --safe #-}

module IncidenceNegative where

open import Agda.Builtin.Bool using (true)
open import Agda.Builtin.List using ([]; _∷_)
open import Agda.Builtin.Equality using (_≡_; refl)
open import Facet.Topology.Boundary
open import Facet.Topology.Incidence

-- Intentionally false: the abstract chain theorem alone does not imply
-- every oriented edge has an opposing occurrence.
openTriangleIsClosed : incidenceIsAccepted
  (closedEdgeWitness (chainTriangle 0 1 2 ∷ [])) ≡ true
openTriangleIsClosed = refl
