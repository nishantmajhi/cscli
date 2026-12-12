{-# LANGUAGE OverloadedStrings #-}

module DispatchSpec (spec) where

import qualified Data.Aeson as Aeson
import qualified Data.ByteString as B
import qualified Data.ByteString.Lazy as BL
import qualified Data.Map.Strict as Map
import Data.Text (Text)
import Test.Hspec

import Cscli.Api.Dispatch
import Cscli.Api.Response
import Cscli.Catalog
import Fixture

get :: FilePath -> B.ByteString -> IO Response
get src path = dispatch (directoryCatalog src) (request path)

getJson :: FilePath -> B.ByteString -> IO Response
getJson src path = dispatch (directoryCatalog src) (request path) {reqJson = True}

decoded :: Response -> Maybe (Map.Map Text Aeson.Value)
decoded = Aeson.decode . BL.fromStrict . resBody

spec :: Spec
spec = around withApiTree $ do
  describe "the fixed routes" $ do
    it "answers / with the welcome text" $ \src -> do
      r <- get src "/"
      resStatus r `shouldBe` 200
      resBody r `shouldBe` "Welcome to the backend of CSCLI!\n- use '/api' endpoint to list all the options\n"

    it "answers /api with the reference, as text even when JSON is asked for" $ \src -> do
      r <- getJson src "/api"
      resStatus r `shouldBe` 200
      resContentType r `shouldBe` "text/plain; charset=utf-8"
      resBody r `shouldSatisfy` B.isInfixOf "CSCLI API Reference"
      resBody r `shouldSatisfy` B.isInfixOf "GET /view/{language_name}/{program_name}"

    it "answers an unknown endpoint with a 404 that echoes the path as it was sent" $ \src -> do
      r <- get src "/nope%20x"
      resStatus r `shouldBe` 404
      resBody r `shouldBe` "Unknown endpoint: '/nope%20x'.\nSee /api for the list of available endpoints.\n"

  describe "/languages" $ do
    it "lists them as text" $ \src -> do
      r <- get src "/languages"
      resBody r `shouldBe` "Supported Languages:\n- alpha\n- beta\n- c#\n- c++\n- empty\n"
      resContentType r `shouldBe` "text/plain; charset=utf-8"

    it "lists them as JSON when asked" $ \src -> do
      r <- getJson src "/languages"
      resContentType r `shouldBe` "application/json"
      resBody r `shouldBe` "{\"languages\":[\"alpha\",\"beta\",\"c#\",\"c++\",\"empty\"]}\n"

  describe "/list" $ do
    it "is a 400 without a language, with or without the trailing slash" $ \src -> do
      mapM_
        ( \path -> do
            r <- get src path
            resStatus r `shouldBe` 400
            resBody r `shouldBe` "Missing language name.\nUsage: /list/{language_name}, e.g. /list/php. See /api for the full reference.\n"
        )
        ["/list", "/list/"]

    it "lists a language's programs, as text and as JSON" $ \src -> do
      (resBody <$> get src "/list/beta") `shouldReturn` "Programs in beta:\n- Makefile\n- one.txt\n- two.txt\n"
      (resBody <$> getJson src "/list/beta") `shouldReturn` "{\"programs\":[\"Makefile\",\"one.txt\",\"two.txt\"]}\n"

    it "says so when a language is empty, rather than printing an empty bullet" $ \src ->
      (resBody <$> get src "/list/empty") `shouldReturn` "Programs in empty: (none found)\n"

    it "reaches the languages whose names need encoding" $ \src -> do
      (resBody <$> get src "/list/c%23") `shouldReturn` "Programs in c#:\n- sharp.cs\n"
      (resBody <$> get src "/list/c%2B%2B") `shouldReturn` "Programs in c++:\n- plus.cpp\n"
      (resBody <$> get src "/list/c++") `shouldReturn` "Programs in c++:\n- plus.cpp\n"

    it "is a 404 pointing at /languages for an unknown language" $ \src -> do
      r <- get src "/list/rust"
      resStatus r `shouldBe` 404
      resBody r `shouldBe` "'rust' is currently not supported.\nSee /languages for the list of supported languages.\n"

    it "names nothing outside the tree, encoded or not" $ \src ->
      mapM_
        ( \path -> do
            r <- get src path
            resStatus r `shouldBe` 404
            resBody r `shouldNotSatisfy` B.isInfixOf "secret"
            resBody r `shouldNotSatisfy` B.isInfixOf "- src"
        )
        ["/list/..", "/list/%2E%2E", "/list/..%2F..", "/list/.", "/list/.git", "/list/%00"]

  describe "/view" $ do
    it "is a 400 without a program" $ \src -> do
      r <- get src "/view"
      resStatus r `shouldBe` 400
      resBody r `shouldBe` "Missing program name.\nUsage: /view/{program_name}, e.g. /view/factorial.php. See /api for the full reference.\n"

    it "returns the source and names its language" $ \src -> do
      r <- get src "/view/two.txt"
      resStatus r `shouldBe` 200
      resBody r `shouldBe` "beta two\n"
      lookup "X-Cscli-Language" (resHeaders r) `shouldBe` Just "beta"

    it "resolves an ambiguous name in language order, and the two-segment form picks the other" $ \src -> do
      first <- get src "/view/one.txt"
      (resBody first, lookup "X-Cscli-Language" (resHeaders first)) `shouldBe` ("alpha one\n", Just "alpha")
      other <- get src "/view/beta/one.txt"
      (resBody other, lookup "X-Cscli-Language" (resHeaders other)) `shouldBe` ("beta one\n", Just "beta")

    it "reaches a program in a language whose name needs encoding" $ \src ->
      (resBody <$> get src "/view/c%23/sharp.cs") `shouldReturn` "sharp\n"

    it "is a 404 for an unknown language in the two-segment form" $ \src -> do
      r <- get src "/view/rust/one.txt"
      resStatus r `shouldBe` 404
      resBody r `shouldSatisfy` B.isPrefixOf "'rust' is currently not supported."

    it "is a 404 pointing at /list for a program in the wrong language, or nowhere" $ \src -> do
      mapM_
        ( \path -> do
            r <- get src path
            resStatus r `shouldBe` 404
            resBody r `shouldSatisfy` B.isInfixOf "See /list/{language_name} to browse available programs."
        )
        ["/view/alpha/two.txt", "/view/nope.txt"]

    it "returns nothing from outside the tree" $ \src ->
      mapM_
        ( \path -> do
            r <- get src path
            resStatus r `shouldBe` 404
            resBody r `shouldNotSatisfy` B.isInfixOf "top secret"
        )
        [ "/view/..%2Fsecret.txt"
        , "/view/..%2F..%2Fsecret.txt"
        , "/view/../secret.txt"
        , "/view/alpha/..%2F..%2Fsecret.txt"
        , "/view/..%2F/secret.txt"
        , "/view/alpha/.hidden"
        , "/view/.hidden"
        , "/view/one.txt%00"
        ]

    it "refuses an oversized program with a 413 that names the size and the limit" $ \src -> do
      writeTree src [("big/huge.txt", B.replicate (fromIntegral maxFileBytes + 1) 0x61)]
      r <- get src "/view/big/huge.txt"
      resStatus r `shouldBe` 413
      resBody r `shouldBe` "Program 'huge.txt' is too large to serve.\nIt is 1048577 bytes and the limit is 1048576.\n"

  describe "JSON errors" $
    it "carry the message and the hint in their own fields" $ \src -> do
      r <- getJson src "/list/rust"
      resContentType r `shouldBe` "application/json"
      decoded r
        `shouldBe` Just
          ( Map.fromList
              [ ("error", Aeson.String "'rust' is currently not supported.")
              , ("hint", Aeson.String "See /languages for the list of supported languages.")
              ]
          )

  describe "caching" $ do
    it "puts an ETag and a Cache-Control on a 200" $ \src -> do
      r <- get src "/languages"
      lookup "ETag" (resHeaders r) `shouldSatisfy` maybe False (\t -> B.length t == 66 && B.head t == 0x22)
      lookup "Cache-Control" (resHeaders r) `shouldBe` Just "public, max-age=300"

    it "puts none on an error" $ \src -> do
      r <- get src "/list/rust"
      lookup "ETag" (resHeaders r) `shouldBe` Nothing

    it "derives the tag from the body, not the route" $ \src -> do
      a <- get src "/view/two.txt"
      b <- get src "/view/beta/two.txt"
      c <- get src "/view/one.txt"
      lookup "ETag" (resHeaders a) `shouldBe` lookup "ETag" (resHeaders b)
      lookup "ETag" (resHeaders a) `shouldNotBe` lookup "ETag" (resHeaders c)

    it "answers a matching If-None-Match with a bodiless 304, and a stale one with a 200" $ \src -> do
      first <- get src "/view/two.txt"
      let Just tag = lookup "ETag" (resHeaders first)
      again <- dispatch (directoryCatalog src) (request "/view/two.txt") {reqIfNoneMatch = Just tag}
      (resStatus again, resBody again) `shouldBe` (304, "")
      lookup "X-Cscli-Language" (resHeaders again) `shouldBe` Just "beta"
      stale <- dispatch (directoryCatalog src) (request "/view/two.txt") {reqIfNoneMatch = Just "\"abc\""}
      resStatus stale `shouldBe` 200

  describe "etagMatches" $ do
    it "accepts a list, a weak tag and a star" $ \_ -> do
      etagMatches "\"a\", \"b\"" "\"b\"" `shouldBe` True
      etagMatches "W/\"b\"" "\"b\"" `shouldBe` True
      etagMatches " * " "\"b\"" `shouldBe` True
      etagMatches "\"a\"" "\"b\"" `shouldBe` False

  describe "unreadable programs" $
    it "are a 500 that says it is the server's fault" $ \_ -> do
      let broken = Catalog "broken" (pure ["x"]) (\_ -> pure (Just ["y"])) (\_ _ -> pure Unreadable)
      r <- dispatch broken (request "/view/x/y")
      resStatus r `shouldBe` 500
      resBody r `shouldSatisfy` B.isInfixOf "this is a problem with the server, not the request"
