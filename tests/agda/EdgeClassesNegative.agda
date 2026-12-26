{-# OPTIONS --safe #-}

module EdgeClassesNegative where

open import Facet.Topology.Boundary
open import Facet.Topology.EdgeClasses

falseClass : SameUnordered (chainEdge 0 1) (chainEdge 0 2)
falseClass = sameOrdered
