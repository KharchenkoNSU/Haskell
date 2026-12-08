import System.IO

main :: IO ()
main = do
 file <- openFile "L1.html" ReadMode
 hSetEncoding file utf8
 content <- hGetContents file
 print (length (filter (== '<') content))
 hClose file
