import System.IO
import GHC.IO.Encoding

main :: IO ()
main = do
 file1 <- openFile "Task4.txt" ReadMode
 hSetEncoding file1 utf8

 cp <- mkTextEncoding "CP866"

 file2 <- openFile "Task5.txt" WriteMode
 hSetEncoding file2 cp

 contents <- hGetContents file1
 hPutStr file2 contents

 hClose file1
 hClose file2
