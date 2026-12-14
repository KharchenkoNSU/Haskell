{-# LANGUAGE QuasiQuotes, FlexibleContexts #-}

import System.IO
import Text.Regex.PCRE.Heavy

main :: IO ()
main = do
 file <- openFile "L1.html" ReadMode
 hSetEncoding file utf8
 content <- hGetContents' file
 hClose file

 let matches = scan [re|(?is)<h([1-6])[^>]*>(.*?)</h\1>|] content
     headers = [unwords (words title) | (_, [_, title]) <- matches]
 

 file <- openFile "Task4.txt" WriteMode
 hSetEncoding file utf8
 hPutStr file (unlines headers)
 hClose file
