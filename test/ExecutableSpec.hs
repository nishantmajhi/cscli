{-# LANGUAGE OverloadedStrings #-}

-- | The built executable, as separate processes: @cscli serve@ in one,
-- the client commands in others, talking over a real socket.
module ExecutableSpec (spec) where

import Control.Exception (bracket)
import qualified Data.ByteString as B
import Network.Socket (close)
import qualified Network.Wai.Handler.Warp as Warp
import System.Environment (getEnvironment)
import System.Exit (ExitCode (..))
import System.FilePath ((</>))
import System.IO
import System.IO.Temp (withSystemTempDirectory)
import System.Process
import Test.Hspec

import Cscli.Catalog (catalogLanguages, directoryCatalog)
import Fixture

-- | A port nothing is listening on right now.
freePort :: IO Int
freePort = do
  (port, sock) <- Warp.openFreePort
  close sock
  pure port

-- | Run @cscli@ with extra environment variables, returning its exit code,
-- stdout and stderr as bytes.
cscli :: [(String, String)] -> [String] -> IO (ExitCode, B.ByteString, B.ByteString)
cscli extra args = do
  env <- getEnvironment
  let p = (proc "cscli" args) {env = Just (extra ++ env), std_in = NoStream, std_out = CreatePipe, std_err = CreatePipe}
  withCreateProcess p $ \_ (Just o) (Just e) h -> do
    hSetBinaryMode o True
    hSetBinaryMode e True
    outBytes <- B.hGetContents o
    errBytes <- B.hGetContents e
    code <- waitForProcess h
    pure (code, outBytes, errBytes)

-- | Start @cscli serve@ and wait until it says it is listening.
withServe :: [String] -> (Int -> Handle -> ProcessHandle -> IO a) -> IO a
withServe args action = do
  port <- freePort
  let p = (proc "cscli" (["serve", "--host", "127.0.0.1", "--port", show port] ++ args)) {std_err = CreatePipe, std_out = NoStream, create_group = True}
  bracket (createProcess p) (\(_, _, _, h) -> terminateProcess h >> waitForProcess h) $ \(_, _, Just e, h) -> do
    banner <- hGetLine e
    banner `shouldContain` ("at http://127.0.0.1:" ++ show port)
    action port e h

spec :: Spec
spec = do
  describe "cscli serve with the built-in programs" $
    it "serves every language under programs/ to the client commands" $
      withServe [] $ \port _ _ -> do
        languages <- catalogLanguages (directoryCatalog "programs")
        (code, o, e) <- cscli [("CSCLI_API_URL", baseUrl port)] ["languages"]
        (code, o, e) `shouldBe` (ExitSuccess, B.concat [l <> "\n" | l <- languages], "")

  describe "cscli serve --root" $ around withClientTree $ do
    it "serves a directory, and view writes the same bytes to a pipe and to a file" $ \root ->
      withServe ["--root", root] $ \port _ _ -> withSystemTempDirectory "e2e" $ \dir -> do
        let env = [("CSCLI_API_URL", baseUrl port)]
        (_, piped, _) <- cscli env ["view", "markup.php"]
        piped `shouldBe` markupSource
        (code, _, _) <- cscli env ["view", "markup.php", "-o", dir </> "m.php"]
        code `shouldBe` ExitSuccess
        B.readFile (dir </> "m.php") `shouldReturn` markupSource
        (_, noeol, _) <- cscli env ["view", "noeol.php"]
        noeol `shouldBe` "<?php echo 1;"

    it "reaches c# and c++, and --language reaches a file another language also has" $ \root ->
      withServe ["--root", root] $ \port _ _ -> do
        let env = [("CSCLI_API_URL", baseUrl port)]
        (_, sharp, _) <- cscli env ["programs", "c#"]
        sharp `shouldBe` "factorial.cs\n"
        (_, plus, _) <- cscli env ["programs", "c++"]
        plus `shouldBe` "factorial.cpp\n"
        (_, py, _) <- cscli env ["view", "factorial.php", "--language", "python"]
        py `shouldBe` "print('python')\n"

    it "maps failures to exit codes: 3 for not found, 4 for no server" $ \root ->
      withServe ["--root", root] $ \port _ _ -> do
        (c1, _, _) <- cscli [("CSCLI_API_URL", baseUrl port)] ["programs", "rust"]
        c1 `shouldBe` ExitFailure 3
        (c2, _, _) <- cscli [("CSCLI_API_URL", baseUrl port)] ["view", "nope.php"]
        c2 `shouldBe` ExitFailure 3
        other <- freePort
        (c3, o3, e3) <- cscli [("CSCLI_API_URL", baseUrl other)] ["languages"]
        (c3, o3) `shouldBe` (ExitFailure 4, "")
        e3 `shouldSatisfy` B.isPrefixOf "Error: Could not reach the cscli API"

    it "stops on Ctrl-C, says so, and exits 130" $ \root ->
      withServe ["--root", root] $ \_ e h -> do
        _ <- hGetLine e -- "Press Ctrl-C to stop."
        interruptProcessGroupOf h
        code <- waitForProcess h
        rest <- B.hGetContents e
        code `shouldBe` ExitFailure 130
        rest `shouldSatisfy` B.isInfixOf "Stopped."

  describe "cscli serve failures" $ do
    it "explains a port that is in use" $
      withServe [] $ \port _ _ -> do
        (code, _, e) <- cscli [] ["serve", "--host", "127.0.0.1", "--port", show port]
        code `shouldBe` ExitFailure 1
        e `shouldSatisfy` B.isInfixOf "Pick another with --port."

    it "refuses a root that is not a directory, and a port that is not a port" $ do
      (c1, _, e1) <- cscli [] ["serve", "--root", "/nonexistent/cscli"]
      c1 `shouldBe` ExitFailure 2
      e1 `shouldSatisfy` B.isInfixOf "is not a directory."
      (c2, _, _) <- cscli [] ["serve", "--port", "70000"]
      c2 `shouldBe` ExitFailure 2
      (c3, _, _) <- cscli [("CSCLI_PORT", "http")] ["serve"]
      c3 `shouldBe` ExitFailure 2

  describe "the executable's interface" $ do
    it "prints short help and exits 2 with no arguments" $ do
      (code, o, e) <- cscli [] []
      (code, o) `shouldBe` (ExitFailure 2, "")
      e `shouldSatisfy` B.isInfixOf "Examples:"

    it "prints the version" $ do
      (code, o, _) <- cscli [] ["--version"]
      (code, o) `shouldBe` (ExitSuccess, "cscli 2.0.0\n")
