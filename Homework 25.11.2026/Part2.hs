import Data.Maybe (fromJust)
import Person

toFormat :: Person -> String
toFormat p = unlines [ 
  "name = "   ++ show (name p), 
  "age = "    ++ show (age p), 
  "weight = " ++ show (weight p)
  ]

fromFormat :: String -> Person
fromFormat text = Person { 
  name   = read (get "name"), 
  age    = read (get "age"), 
  weight = read (get "weight")
  }
  where
    parseLine line = let w = words line in (head w, unwords (drop 2 w))
    pairs = map parseLine (lines text)
    get k = fromJust (lookup k pairs)

main :: IO ()
main = do
  let p1 = Person "Winnie the Pooh" 7 20.5

  writeFile "Part2.txt" (toFormat p1)

  content <- readFile "Part2.txt"
  let p2 = fromFormat content

  print p2
  print (p1 == p2)
