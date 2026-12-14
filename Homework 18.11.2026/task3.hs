{-# LANGUAGE QuasiQuotes, FlexibleContexts #-}

import System.IO
import Text.Regex.PCRE.Heavy

main :: IO ()
main = do
 file <- openFile "L1.html" ReadMode
 hSetEncoding file utf8
 content <- hGetContents' file
 hClose file
     
 let matches = scan [re|(?is)<a\s+(?:[^>]*\s)?href\s*=\s*"(https://[^"]+)"|] content
     urls = [u | (_, [u]) <- matches]

 file <- openFile "Task3.txt" WriteMode
 hSetEncoding file utf8
 hPutStr file (unlines urls)
 hClose file
