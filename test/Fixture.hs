{-# LANGUAGE OverloadedStrings #-}

-- | Throwaway trees, servers and terminals for the specs.
module Fixture
  ( withApiTree
  , withClientTree
  , markupSource
  , writeTree
  , withCatalogServer
  , withTreeServer
  , Captured (..)
  , runCaptured
  , runCapturedTty
  , TtyFlags (..)
  , noTty
  , allTty
  , baseUrl
  ) where

import qualified Data.ByteString as B
import System.Directory (createDirectoryIfMissing)
import System.Exit (ExitCode)
import System.FilePath (takeDirectory, (</>))
import System.IO
import System.IO.Temp (withSystemTempDirectory)
import qualified Network.Wai.Handler.Warp as Warp

import Cscli.Api.Server (application)
import Cscli.Catalog
import Cscli.Cli (runCli)
import Cscli.Cli.Terminal (Terminal (..))

writeTree :: FilePath -> [(FilePath, B.ByteString)] -> IO ()
writeTree root files =
  mapM_
    ( \(path, contents) -> do
        createDirectoryIfMissing True (takeDirectory (root </> path))
        B.writeFile (root </> path) contents
    )
    files

-- | The tree the API's own tests used, awkward in the ways the code has to
-- survive. The function gets the directory to serve, @root/src@; @root@
-- also has @secret.txt@, which no request may ever name or read.
--
-- > root/secret.txt          outside the served tree
-- > root/src/alpha/one.txt   \_ the same program name in two languages
-- > root/src/beta/one.txt    /
-- > root/src/beta/two.txt
-- > root/src/beta/Makefile   a program with no extension
-- > root/src/c#/sharp.cs     a language whose name needs encoding
-- > root/src/c++/plus.cpp    and the other one
-- > root/src/alpha/.hidden   a dotfile, never listed
-- > root/src/.git/config     a hidden directory, never a language
-- > root/src/empty/          a language with nothing in it
withApiTree :: (FilePath -> IO a) -> IO a
withApiTree action = withSystemTempDirectory "cscli-api" $ \root -> do
  writeTree
    root
    [ ("secret.txt", "top secret\n")
    , ("src/alpha/one.txt", "alpha one\n")
    , ("src/alpha/.hidden", "should never be listed\n")
    , ("src/beta/one.txt", "beta one\n")
    , ("src/beta/two.txt", "beta two\n")
    , ("src/beta/Makefile", "all:\n")
    , ("src/c#/sharp.cs", "sharp\n")
    , ("src/c++/plus.cpp", "plus\n")
    , ("src/.git/config", "[core]\n")
    ]
  createDirectoryIfMissing True (root </> "src" </> "empty")
  action (root </> "src")

-- | Source that a console formatter would rewrite if it were ever passed
-- through one. The PHP client did exactly that.
markupSource :: B.ByteString
markupSource = "A <info>x</info> </> y \\< z\nif (a<b && c>d) {}\n\ESC[31mnot red\ESC[0m"

-- | The tree the client's end-to-end tests used.
withClientTree :: (FilePath -> IO a) -> IO a
withClientTree action = withSystemTempDirectory "cscli-programs" $ \root -> do
  writeTree
    root
    [ ("php/factorial.php", "<?php\necho 'php';\n")
    , ("php/markup.php", markupSource)
    , ("php/noeol.php", "<?php echo 1;")
    , ("python/factorial.php", "print('python')\n")
    , ("python/factorial.py", "print('factorial')\n")
    , ("python/hello.py", "print('hello')\n")
    , ("c#/factorial.cs", "class Factorial {}\n")
    , ("c++/factorial.cpp", "int main() {}\n")
    , ("empty/.gitkeep", "")
    ]
  action root

-- | Serve a catalog on a free port for the length of an action.
withCatalogServer :: Catalog -> (Int -> IO a) -> IO a
withCatalogServer catalog = Warp.testWithApplication (pure (application (\_ _ _ -> pure ()) catalog))

withTreeServer :: FilePath -> (Int -> IO a) -> IO a
withTreeServer = withCatalogServer . directoryCatalog

baseUrl :: Int -> String
baseUrl port = "http://127.0.0.1:" ++ show port

data TtyFlags = TtyFlags {ttyIn, ttyOut, ttyErr :: Bool}

noTty, allTty :: TtyFlags
noTty = TtyFlags False False False
allTty = TtyFlags True True True

data Captured = Captured
  { exitCode :: ExitCode
  , out :: B.ByteString
  , err :: B.ByteString
  }
  deriving (Show)

-- | Run the program in-process, with no terminal anywhere, the given
-- environment and nothing on stdin.
runCaptured :: [(String, String)] -> [String] -> IO Captured
runCaptured = runCapturedTty noTty ""

-- | Run the program in-process with streams that claim to be terminals or
-- not, and the given bytes on stdin.
runCapturedTty :: TtyFlags -> B.ByteString -> [(String, String)] -> [String] -> IO Captured
runCapturedTty flags input env args = withSystemTempDirectory "cscli-run" $ \dir -> do
  B.writeFile (dir </> "in") input
  hIn <- openBinaryFile (dir </> "in") ReadMode
  hOut <- openBinaryFile (dir </> "out") WriteMode
  hErr <- openBinaryFile (dir </> "err") WriteMode
  code <-
    runCli
      Terminal
        { termIn = hIn
        , termOut = hOut
        , termErr = hErr
        , inIsTty = ttyIn flags
        , outIsTty = ttyOut flags
        , errIsTty = ttyErr flags
        , -- a pager would wait for a person; tests never want one
          termEnv = ("CSCLI_PAGER", "") : env
        }
      args
  mapM_ hClose [hIn, hOut, hErr]
  Captured code <$> B.readFile (dir </> "out") <*> B.readFile (dir </> "err")
