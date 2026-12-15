module Main where

import Person

main :: IO ()
main = do
  let p1 = Person "Winnie the Pooh" 7 20.5
  
  writeFile "Part1.txt" (show p1)
  
  content <- readFile "Part1.txt"
  let p2 = read content :: Person
  
  print p2
  print (p1 == p2)
