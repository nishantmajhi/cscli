{-# LANGUAGE OverloadedStrings #-}

-- | The commands, run in-process against a real server, with terminals that
-- are or are not TTYs.
module CliSpec (spec) where

import qualified Data.Aeson as Aeson
import qualified Data.ByteString as B
import qualified Data.ByteString.Lazy as BL
import System.Directory (doesFileExist, listDirectory)
import System.Exit (ExitCode (..))
import System.FilePath ((</>))
import System.IO.Temp (withSystemTempDirectory)
import Test.Hspec

import Cscli.Cli.Commands (suggestions)
import Fixture

json :: B.ByteString -> Maybe Aeson.Value
json = Aeson.decode . BL.fromStrict

spec :: Spec
spec = do
  describe "against a server" $ around (\run -> withClientTree (\root -> withTreeServer root (\port -> run [("CSCLI_API_URL", baseUrl port)]))) $ do
    describe "languages" $ do
      it "prints one name per line when stdout is not a terminal, and nothing else" $ \env -> do
        r <- runCaptured env ["languages"]
        exitCode r `shouldBe` ExitSuccess
        out r `shouldBe` "c#\nc++\nempty\nphp\npython\n"
        err r `shouldBe` ""

      it "prints a heading and a next step for a person at a terminal" $ \env -> do
        r <- runCapturedTty allTty "" (("NO_COLOR", "1") : env) ["languages"]
        out r `shouldBe` "Supported languages\n  c#\n  c++\n  empty\n  php\n  python\n"
        err r `shouldBe` "Run 'cscli programs LANGUAGE' to see the programs in one.\n"

      it "uses bold for the heading only when colour is allowed" $ \env -> do
        coloured <- runCapturedTty allTty "" env ["languages"]
        out coloured `shouldSatisfy` B.isPrefixOf "\ESC[1mSupported languages\ESC[0m\n"
        mapM_
          ( \(extra, args) -> do
              r <- runCapturedTty allTty "" (extra ++ env) ("languages" : args)
              out r `shouldNotSatisfy` B.isInfixOf "\ESC["
          )
          [([("NO_COLOR", "1")], []), ([("CSCLI_NO_COLOR", "yes")], []), ([("TERM", "dumb")], []), ([], ["--no-color"])]

      it "--plain gives the piped form even at a terminal" $ \env -> do
        r <- runCapturedTty allTty "" env ["languages", "--plain"]
        out r `shouldBe` "c#\nc++\nempty\nphp\npython\n"

      it "--json is the list, before or after the command" $ \env -> do
        a <- runCaptured env ["languages", "--json"]
        b <- runCaptured env ["--json", "languages"]
        json (out a) `shouldBe` Just (Aeson.object ["languages" Aeson..= ["c#", "c++", "empty", "php", "python" :: String]])
        out b `shouldBe` out a

    describe "programs" $ do
      it "lists a language, c# included" $ \env -> do
        (out <$> runCaptured env ["programs", "php"]) `shouldReturn` "factorial.php\nmarkup.php\nnoeol.php\n"
        (out <$> runCaptured env ["programs", "c#"]) `shouldReturn` "factorial.cs\n"

      it "--json names the language and the programs" $ \env -> do
        r <- runCaptured env ["programs", "c++", "--json"]
        json (out r) `shouldBe` Just (Aeson.object ["language" Aeson..= ("c++" :: String), "programs" Aeson..= ["factorial.cpp" :: String]])

      it "says so on stderr when a language has nothing, and still succeeds" $ \env -> do
        r <- runCaptured env ["programs", "empty"]
        (exitCode r, out r, err r) `shouldBe` (ExitSuccess, "", "No programs found for 'empty'.\n")

      it "for an unknown language: an error, a suggestion, a next step, exit 3" $ \env -> do
        r <- runCaptured env ["programs", "pyhton"]
        exitCode r `shouldBe` ExitFailure 3
        out r `shouldBe` ""
        err r
          `shouldBe` "Error: 'pyhton' is currently not supported.\nDid you mean 'python'?\nRun 'cscli languages' to see the language names.\n"

      it "treats . and .. as names the server does not have" $ \env -> do
        mapM_
          ( \name -> do
              r <- runCaptured env ["programs", name]
              exitCode r `shouldBe` ExitFailure 3
              out r `shouldBe` ""
          )
          [".", ".."]

      it "refuses an empty language before asking the server" $ \env -> do
        r <- runCaptured env ["programs", ""]
        exitCode r `shouldBe` ExitFailure 2

    describe "view" $ do
      it "prints the source byte for byte, adding nothing, even what looks like markup or escapes" $ \env -> do
        (out <$> runCaptured env ["view", "markup.php"]) `shouldReturn` markupSource
        (out <$> runCaptured env ["view", "noeol.php"]) `shouldReturn` "<?php echo 1;"
        coloured <- runCapturedTty allTty "" env ["view", "markup.php"]
        out coloured `shouldBe` markupSource

      it "takes the first language alphabetically, or the one named with -l / --language" $ \env -> do
        (out <$> runCaptured env ["view", "factorial.php"]) `shouldReturn` "<?php\necho 'php';\n"
        (out <$> runCaptured env ["view", "factorial.php", "-l", "python"]) `shouldReturn` "print('python')\n"
        (out <$> runCaptured env ["view", "--language", "python", "factorial.php"]) `shouldReturn` "print('python')\n"

      it "treats an empty --language as none" $ \env ->
        (out <$> runCaptured env ["view", "factorial.php", "-l", ""]) `shouldReturn` "<?php\necho 'php';\n"

      it "says where a program came from with --verbose, on stderr" $ \env -> do
        r <- runCaptured env ["view", "factorial.cs", "--verbose"]
        out r `shouldBe` "class Factorial {}\n"
        err r `shouldSatisfy` B.isInfixOf "Found in c#."
        err r `shouldSatisfy` B.isInfixOf "GET http://127.0.0.1:"

      it "--json gives the program, its language and its source" $ \env -> do
        r <- runCaptured env ["view", "hello.py", "--json"]
        json (out r)
          `shouldBe` Just (Aeson.object ["program" Aeson..= ("hello.py" :: String), "language" Aeson..= ("python" :: String), "source" Aeson..= ("print('hello')\n" :: String)])

      it "for a missing program in a language: a suggestion from that language, exit 3" $ \env -> do
        r <- runCaptured env ["view", "fact.py", "-l", "python"]
        exitCode r `shouldBe` ExitFailure 3
        err r
          `shouldBe` "Error: Program 'fact.py' not found.\nDid you mean 'factorial.py'?\nRun 'cscli programs python' to see the programs in python.\n"

      it "for a missing program anywhere: the server's message and how to browse" $ \env -> do
        r <- runCaptured env ["view", "nope.php"]
        exitCode r `shouldBe` ExitFailure 3
        err r `shouldBe` "Error: Program 'nope.php' not found.\nRun 'cscli programs LANGUAGE' to see what a language has.\n"

    describe "view --output" $ do
      it "writes exactly the bytes view prints, and says so on stderr" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        let target = dir </> "m.php"
        r <- runCaptured env ["view", "markup.php", "-o", target]
        exitCode r `shouldBe` ExitSuccess
        out r `shouldBe` ""
        err r `shouldBe` B.concat ["Saved markup.php (php) to ", bytes target, ".\n"]
        B.readFile target `shouldReturn` markupSource

      it "- means stdout" $ \env ->
        (out <$> runCaptured env ["view", "hello.py", "-o", "-"]) `shouldReturn` "print('hello')\n"

      it "will not overwrite without a terminal to ask on, and says how to insist" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        let target = dir </> "keep.py"
        B.writeFile target "keep me"
        r <- runCaptured env ["view", "hello.py", "-o", target]
        exitCode r `shouldBe` ExitFailure 1
        err r `shouldBe` B.concat ["Error: '", bytes target, "' already exists.\nPass --force to overwrite it.\n"]
        B.readFile target `shouldReturn` "keep me"

      it "overwrites with --force" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        let target = dir </> "x.py"
        B.writeFile target "old"
        r <- runCaptured env ["view", "hello.py", "-o", target, "--force"]
        exitCode r `shouldBe` ExitSuccess
        B.readFile target `shouldReturn` "print('hello')\n"

      it "asks at a terminal: yes overwrites, anything else leaves the file alone" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        let target = dir </> "x.py"
        B.writeFile target "old"
        no <- runCapturedTty allTty "\n" env ["view", "hello.py", "-o", target]
        exitCode no `shouldBe` ExitFailure 1
        err no `shouldSatisfy` B.isInfixOf "already exists. Overwrite it? [y/N] "
        B.readFile target `shouldReturn` "old"
        yes <- runCapturedTty allTty "y\n" env ["view", "hello.py", "-o", target]
        exitCode yes `shouldBe` ExitSuccess
        B.readFile target `shouldReturn` "print('hello')\n"

      it "never asks with --no-input" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        let target = dir </> "x.py"
        B.writeFile target "old"
        r <- runCapturedTty allTty "y\n" env ["view", "hello.py", "-o", target, "--no-input"]
        exitCode r `shouldBe` ExitFailure 1
        err r `shouldNotSatisfy` B.isInfixOf "[y/N]"
        B.readFile target `shouldReturn` "old"

      it "refuses before fetching anything, and leaves no temporary files" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        let target = dir </> "x.py"
        B.writeFile target "old"
        _ <- runCaptured (("CSCLI_API_URL", "http://127.0.0.1:9") : env) ["view", "hello.py", "-o", target]
        listDirectory dir `shouldReturn` ["x.py"]
        _ <- runCaptured env ["view", "hello.py", "-o", dir </> "new.py"]
        listDirectory dir >>= (`shouldMatchList` ["x.py", "new.py"])

      it "explains a file it cannot write" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        r <- runCaptured env ["view", "hello.py", "-o", dir </> "missing" </> "x.py"]
        exitCode r `shouldBe` ExitFailure 1
        err r `shouldSatisfy` B.isInfixOf "does not exist. Create it first, or write somewhere else."
        dirErr <- runCaptured env ["view", "hello.py", "-o", dir]
        err dirErr `shouldSatisfy` B.isInfixOf "is a directory."

    describe "--quiet" $ do
      it "still prints the result: the source, the lists and the JSON" $ \env -> do
        (out <$> runCaptured env ["view", "hello.py", "-q"]) `shouldReturn` "print('hello')\n"
        (out <$> runCaptured env ["-q", "programs", "c#"]) `shouldReturn` "factorial.cs\n"
        q <- runCaptured env ["languages", "--json", "--quiet"]
        json (out q) `shouldSatisfy` (/= Nothing)

      it "still reports errors, with their hints" $ \env -> do
        r <- runCaptured env ["programs", "rust", "-q"]
        exitCode r `shouldBe` ExitFailure 3
        err r `shouldSatisfy` B.isInfixOf "Error: 'rust' is currently not supported."
        err r `shouldSatisfy` B.isInfixOf "Run 'cscli languages'"

      it "hides the save confirmation, the empty-list note and the next steps" $ \env -> withSystemTempDirectory "out" $ \dir -> do
        saved <- runCaptured env ["view", "hello.py", "-o", dir </> "h.py", "-q"]
        (exitCode saved, err saved) `shouldBe` (ExitSuccess, "")
        doesFileExist (dir </> "h.py") `shouldReturn` True
        empty <- runCaptured env ["programs", "empty", "-q"]
        (out empty, err empty) `shouldBe` ("", "")
        tty <- runCapturedTty allTty "" (("NO_COLOR", "1") : env) ["languages", "-q"]
        err tty `shouldBe` ""

  describe "without a server" $ do
    it "says it could not reach the API, how to fix it, and exits 4" $ do
      r <- runCaptured [("CSCLI_API_URL", "http://127.0.0.1:9")] ["languages"]
      exitCode r `shouldBe` ExitFailure 4
      out r `shouldBe` ""
      err r
        `shouldBe` "Error: Could not reach the cscli API at http://127.0.0.1:9.\nIs the server running? Start one with 'cscli serve', or point --api-url\nor CSCLI_API_URL at another.\n"

    it "lets --api-url win over CSCLI_API_URL, and treats an empty CSCLI_API_URL as unset" $ do
      a <- runCaptured [("CSCLI_API_URL", "http://127.0.0.1:1")] ["languages", "--api-url", "http://127.0.0.1:9"]
      err a `shouldSatisfy` B.isInfixOf "http://127.0.0.1:9."
      b <- runCaptured [("CSCLI_API_URL", "")] ["languages"]
      err b `shouldSatisfy` B.isInfixOf "http://localhost:6300."

    it "rejects a bad URL or timeout as usage errors" $ do
      (exitCode <$> runCaptured [] ["languages", "--api-url", "localhost:6300"]) `shouldReturn` ExitFailure 2
      (exitCode <$> runCaptured [("CSCLI_TIMEOUT", "soon")] ["languages"]) `shouldReturn` ExitFailure 2
      (exitCode <$> runCaptured [] ["languages", "--timeout", "0"]) `shouldReturn` ExitFailure 2

  describe "usage" $ do
    it "a bare cscli prints short help on stderr and exits 2" $ do
      r <- runCaptured [] []
      exitCode r `shouldBe` ExitFailure 2
      out r `shouldBe` ""
      err r `shouldSatisfy` B.isInfixOf "Run 'cscli --help' for every command and option."

    it "--help, -h, help and help COMMAND print to stdout and exit 0" $ do
      mapM_
        ( \args -> do
            r <- runCaptured [] args
            exitCode r `shouldBe` ExitSuccess
            out r `shouldSatisfy` B.isInfixOf "Usage: cscli"
            err r `shouldBe` ""
        )
        [["--help"], ["-h"], ["help"], ["help", "view"], ["view", "--help"], ["view", "x.php", "-o", "y", "-h"]]
      (out <$> runCaptured [] ["help", "view"]) `shouldReturn'` B.isInfixOf "Usage: cscli view PROGRAM"

    it "--version prints the version" $
      (out <$> runCaptured [] ["--version"]) `shouldReturn` "cscli 2.0.0\n"

    it "a mistyped command is a usage error with a suggestion, and is never run" $ do
      r <- runCaptured [] ["lang"]
      exitCode r `shouldBe` ExitFailure 2
      err r `shouldSatisfy` B.isInfixOf "Did you mean 'cscli languages'?"
      typo <- runCaptured [] ["languges"]
      err typo `shouldSatisfy` B.isInfixOf "languages"

    it "a missing argument shows that command's help and exits 2" $ do
      r <- runCaptured [] ["view"]
      exitCode r `shouldBe` ExitFailure 2
      err r `shouldSatisfy` B.isInfixOf "Usage: cscli view PROGRAM"

  describe "suggestions" $ do
    it "finds near misses, case differences and prefixes" $ do
      suggestions "pyhton" ["c", "php", "python"] `shouldBe` ["python"]
      suggestions "PHP" ["c", "php", "python"] `shouldBe` ["php"]
      suggestions "fact.py" ["factorial.py", "hello.py"] `shouldBe` ["factorial.py"]
      suggestions "zzz" ["c", "php"] `shouldBe` []
  where
    bytes = B.pack . map (fromIntegral . fromEnum)
    shouldReturn' action p = action >>= (`shouldSatisfy` p)
