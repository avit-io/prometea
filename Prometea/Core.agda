{-# OPTIONS --safe --without-K #-}

module Prometea.Core where

open import Data.List    using (List)
open import Data.Product using (_×_)

-- Abstract model: concrete parameters are chosen by the consumer.
record Model : Set₁ where
  field
    Time   : Set
    Val    : Set
    Series : Set  -- labelled time series (label-set → Time → Val, abstracted)

-- The three ground types of Prometheus query expressions.
data PromType : Set where
  Scalar        : PromType
  InstantVector : PromType
  RangeVector   : PromType

-- A range sample: one series with its (time, value) history over a window.
RangeSample : (M : Model) → Set
RangeSample M = Model.Series M × List (Model.Time M × Model.Val M)

-- Denotation: the Agda type of a PromType value under model M.
Denote : (M : Model) → PromType → Set
Denote M Scalar        = Model.Val M
Denote M InstantVector = List (Model.Series M)
Denote M RangeVector   = List (RangeSample M)
