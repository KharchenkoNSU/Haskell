import System.IO

main :: IO ()
main = do
 file <- openFile "L1.html" ReadMode
 hSetEncoding file utf8
 content <- hGetContents' file
 hClose file

 let third = [l | (i, l) <- zip [1 ..] (lines content), i `mod` 3 == 0]

 file <- openFile "Task2.txt" WriteMode
 hSetEncoding file utf8
 hPutStr file (unlines third)
 hClose file
