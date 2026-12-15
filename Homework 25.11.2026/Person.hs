module Person where

data Person = Person {
     name :: String,
     age :: Int,
     weight :: Double
} deriving (Eq, Show, Read)
