{-# LANGUAGE OverloadedStrings #-}

module ClientSpec (spec) where

import Control.Concurrent (threadDelay)
import Data.IORef
import qualified Data.ByteString as B
import qualified Data.ByteString.Lazy as BL
import qualified Network.HTTP.Types as H
import qualified Network.Wai as Wai
import qualified Network.Wai.Handler.Warp as Warp
import Test.Hspec

import Cscli.Client
import Fixture

-- | A server that records each raw path it is asked for and answers with a
-- canned response.
withCanned :: Wai.Response -> (IORef [B.ByteString] -> Int -> IO a) -> IO a
withCanned canned action = do
  seen <- newIORef []
  let app req respond = do
        modifyIORef seen (++ [Wai.rawPathInfo req])
        respond canned
  Warp.testWithApplication (pure app) (action seen)

client :: String -> IO Client
client url = either (error . show) id <$> newClient (ClientConfig url 5)

text :: Int -> BL.ByteString -> Wai.Response
text code = Wai.responseLBS (H.mkStatus code "") [(H.hContentType, "text/plain")]

spec :: Spec
spec = do
  describe "against the real API" $ around (\run -> withClientTree (\root -> withTreeServer root run)) $ do
    it "fetches the languages and the programs" $ \port -> do
      c <- client (baseUrl port)
      fetchLanguages c `shouldReturn` Right ["c#", "c++", "empty", "php", "python"]
      fetchPrograms c "php" `shouldReturn` Right ["factorial.php", "markup.php", "noeol.php"]
      fetchPrograms c "empty" `shouldReturn` Right []

    it "reaches c# and c++" $ \port -> do
      c <- client (baseUrl port)
      fetchPrograms c "c#" `shouldReturn` Right ["factorial.cs"]
      fetchPrograms c "c++" `shouldReturn` Right ["factorial.cpp"]

    it "returns a program byte for byte, with the language it came from" $ \port -> do
      c <- client (baseUrl port)
      fetchProgram c Nothing "markup.php" `shouldReturn` Right (Viewed markupSource (Just "php"))
      fetchProgram c Nothing "noeol.php" `shouldReturn` Right (Viewed "<?php echo 1;" (Just "php"))

    it "takes a program from a named language" $ \port -> do
      c <- client (baseUrl port)
      fetchProgram c Nothing "factorial.php" `shouldReturn` Right (Viewed "<?php\necho 'php';\n" (Just "php"))
      fetchProgram c (Just "python") "factorial.php" `shouldReturn` Right (Viewed "print('python')\n" (Just "python"))

    it "reports a 404 with the server's message and hint" $ \port -> do
      c <- client (baseUrl port)
      fetchPrograms c "rust"
        `shouldReturn` Left (NotFound "'rust' is currently not supported." (Just "See /languages for the list of supported languages."))
      fetchProgram c Nothing "nope.php"
        `shouldReturn` Left (NotFound "Program 'nope.php' not found." (Just "See /list/{language_name} to browse available programs."))

    it "sends a name that is only dots encoded, so it is a name and not a path step" $ \port -> do
      c <- client (baseUrl port)
      r1 <- fetchPrograms c ".."
      r2 <- fetchPrograms c "."
      r3 <- fetchProgram c Nothing ".."
      mapM_ (`shouldSatisfy` isNotFound) [() <$ r1, () <$ r2, () <$ r3]

  describe "requests" $ do
    it "asks each route relative to the base URL, path and all" $
      withCanned (text 200 "Supported Languages:\n- a\n") $ \seen port -> do
        mapM_
          ( \url -> do
              c <- client url
              _ <- fetchLanguages c
              _ <- fetchPrograms c "c#"
              _ <- fetchProgram c Nothing "c++.cpp"
              _ <- fetchProgram c (Just "c++") "x y.cpp"
              pure ()
          )
          [baseUrl port ++ "/api-root", baseUrl port ++ "/api-root/"]
        readIORef seen
          `shouldReturn` concat
            (replicate 2 ["/api-root/languages", "/api-root/list/c%23", "/api-root/view/c%2B%2B.cpp", "/api-root/view/c%2B%2B/x%20y.cpp"])

    it "encodes dots-only names entirely" $ do
      encodeSegment ".." `shouldBe` "%2E%2E"
      encodeSegment "." `shouldBe` "%2E"
      encodeSegment "a..b" `shouldBe` "a..b"
      encodeSegment "caf\xC3\xA9" `shouldBe` "caf%C3%A9"

    it "builds URLs without doubling slashes" $ do
      requestUrl "http://h:1/" ["languages"] `shouldBe` "http://h:1/languages"
      requestUrl "http://h:1/x" ["list", "c#"] `shouldBe` "http://h:1/x/list/c%23"

  describe "responses" $ do
    it "parses a server that answers lists in plain text" $
      withCanned (text 200 "Supported Languages:\n- a\n- b c\n") $ \_ port -> do
        c <- client (baseUrl port)
        fetchLanguages c `shouldReturn` Right ["a", "b c"]

    it "keeps names that are not UTF-8 as the bytes they were" $
      withCanned (text 200 "Programs in x:\n- caf\xE9.php\n") $ \_ port -> do
        c <- client (baseUrl port)
        fetchPrograms c "x" `shouldReturn` Right ["caf\xE9.php"]

    it "turns a 404 with an empty body into a message all the same" $
      withCanned (text 404 "") $ \_ port -> do
        c <- client (baseUrl port)
        fetchLanguages c `shouldReturn` Left (NotFound "HTTP 404" Nothing)

    it "reports any other failure with its status" $
      withCanned (text 500 "boom\n") $ \_ port -> do
        c <- client (baseUrl port)
        fetchLanguages c `shouldReturn` Left (ServerError 500 "boom" Nothing)

    it "says when JSON is not the API's" $
      withCanned (Wai.responseLBS H.status200 [(H.hContentType, "application/json")] "{\"other\":1}") $ \_ port -> do
        c <- client (baseUrl port)
        fetchLanguages c `shouldReturn` Left (BadResponse "its JSON has no \"languages\" list")

  describe "failures to connect" $ do
    it "is Unreachable when nothing is listening" $ do
      c <- client "http://127.0.0.1:9"
      r <- fetchLanguages c
      r `shouldSatisfy` \x -> case x of Left (Unreachable _ _) -> True; _ -> False

    it "times out rather than hanging" $ do
      let slow _ respond = threadDelay 5000000 >> respond (text 200 "")
      Warp.testWithApplication (pure slow) $ \port -> do
        c <- either (error . show) id <$> newClient (ClientConfig (baseUrl port) 1)
        fetchLanguages c `shouldReturn` Left (TimedOut (baseUrl port ++ "/languages") 1)

    it "refuses a URL that is not http or https" $ do
      mapM_
        (\u -> (either Just (const Nothing) <$> newClient (ClientConfig u 5)) `shouldReturn` Just (InvalidUrl u))
        ["localhost:6300", "ftp://x", "", "http//x"]
  where
    isNotFound (Left (NotFound _ _)) = True
    isNotFound _ = False
