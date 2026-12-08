import System.IO
import Text.Regex.PCRE

main :: IO ()
main = do
 file <- openFile "L1.html" ReadMode
 hSetEncoding file utf8
 content <- hGetContents' file
 hClose file
 
 let pat = "<a[^>]*href=\"(https://[^\"]+)\""
     ms = concat [line =~ pat :: [[String]] | line <- lines content]
     urls = [u | (_:u:_) <- ms]

 file <- openFile "Task3.txt" WriteMode
 hSetEncoding file utf8
 hPutStr file (unlines urls)
 hClose file
