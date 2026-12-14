import Data.Char (ord)
import System.IO
import Text.Regex.PCRE

main :: IO ()
main = do
 file <- openFile "L1.html" ReadMode
 hSetEncoding file utf8
 content <- hGetContents' file
 hClose file
     
 let asciiContent = map (\c -> if ord c > 127 then ' ' else c) content
     pat = "(?is)<a\\s+(?:[^>]*\\s)?href\\s*=\\s*\"(https://[^\"]+)\""
     ms = asciiContent =~ pat :: [[String]]
     urls = [u | (_:u:_) <- ms]

 file <- openFile "Task3.txt" WriteMode
 hSetEncoding file utf8
 hPutStr file (unlines urls)
 hClose file
