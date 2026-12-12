{-# LANGUAGE OverloadedStrings #-}

-- | The API over a real socket, against the programs built into the
-- executable.
module ServerSpec (spec) where

import qualified Data.ByteString as B
import qualified Data.ByteString.Lazy as BL
import qualified Network.HTTP.Client as HC
import qualified Network.HTTP.Types as H
import Test.Hspec

import Cscli.Catalog
import Cscli.Catalog.Builtin
import Fixture

data Got = Got {status :: Int, headers :: H.ResponseHeaders, body :: B.ByteString}

send :: HC.Manager -> Int -> B.ByteString -> B.ByteString -> H.RequestHeaders -> IO Got
send manager port method path hs = do
  -- The path goes out exactly as written: no normalising of dots or escapes.
  let req =
        HC.defaultRequest
          { HC.host = "127.0.0.1"
          , HC.port = port
          , HC.method = method
          , HC.path = path
          , HC.requestHeaders = hs
          }
  r <- HC.httpLbs req manager
  pure (Got (H.statusCode (HC.responseStatus r)) (HC.responseHeaders r) (BL.toStrict (HC.responseBody r)))

spec :: Spec
spec = around (\run -> withCatalogServer builtinCatalog $ \port -> HC.newManager HC.defaultManagerSettings >>= \m -> run (m, port)) $ do
  let get (m, port) path = send m port "GET" path []

  it "lists every language under programs/" $ \s -> do
    r <- get s "/languages"
    languages <- catalogLanguages (directoryCatalog "programs")
    body r `shouldBe` ("Supported Languages:\n" <> B.concat ["- " <> l <> "\n" | l <- languages])

  it "sends the charset and the length" $ \s -> do
    r <- get s "/languages"
    lookup H.hContentType (headers r) `shouldBe` Just "text/plain; charset=utf-8"
    lookup H.hContentLength (headers r) `shouldBe` Just (B.pack (map (fromIntegral . fromEnum) (show (B.length (body r)))))

  it "answers a JSON client in JSON" $ \(m, port) -> do
    r <- send m port "GET" "/list/php" [(H.hAccept, "application/json")]
    lookup H.hContentType (headers r) `shouldBe` Just "application/json"
    body r `shouldSatisfy` B.isPrefixOf "{\"programs\":[\""
    body r `shouldSatisfy` B.isInfixOf "\"factorial.php\""

  it "answers for c# and c++" $ \s -> do
    sharp <- body <$> get s "/list/c%23"
    sharp `shouldSatisfy` B.isPrefixOf "Programs in c#:\n"
    sharp `shouldSatisfy` B.isInfixOf "\n- factorial.cs\n"
    plus <- body <$> get s "/list/c%2B%2B"
    plus `shouldSatisfy` B.isPrefixOf "Programs in c++:\n"
    plus `shouldSatisfy` B.isInfixOf "\n- factorial.cpp\n"

  it "returns a .php program's source rather than running it" $ \s -> do
    r <- get s "/view/factorial.php"
    status r `shouldBe` 200
    body r `shouldSatisfy` B.isPrefixOf "<?php"
    lookup "X-Cscli-Language" (headers r) `shouldBe` Just "php"

  it "sends 404 and 400 on the status line" $ \s -> do
    (status <$> get s "/view/nope.php") `shouldReturn` 404
    (status <$> get s "/list/rust") `shouldReturn` 404
    (status <$> get s "/list") `shouldReturn` 400
    (status <$> get s "/nope") `shouldReturn` 404

  it "reads nothing outside the tree, however the path is spelled" $ \s ->
    mapM_
      ( \path -> do
          r <- get s path
          status r `shouldBe` 404
          body r `shouldNotSatisfy` B.isInfixOf "module "
      )
      ["/view/..%2F..%2Fcscli.cabal", "/view/../cscli.cabal", "/list/..", "/list/..%2F..", "/view/..%2Fsrc%2FCscli%2FCatalog.hs"]

  it "answers a conditional request with a bodiless 304" $ \(m, port) -> do
    first <- send m port "GET" "/view/factorial.php" []
    let Just tag = lookup H.hETag (headers first)
    again <- send m port "GET" "/view/factorial.php" [(H.hIfNoneMatch, tag)]
    status again `shouldBe` 304
    body again `shouldBe` ""

  it "answers HEAD with the headers and no body" $ \(m, port) -> do
    r <- send m port "HEAD" "/languages" []
    status r `shouldBe` 200
    body r `shouldBe` ""

  it "refuses other methods with a 405 that says which are allowed" $ \(m, port) -> do
    r <- send m port "POST" "/languages" []
    status r `shouldBe` 405
    lookup "Allow" (headers r) `shouldBe` Just "GET, HEAD"

  it "still says welcome at the root and serves /api as text" $ \s -> do
    (body <$> get s "/") `shouldReturn` "Welcome to the backend of CSCLI!\n- use '/api' endpoint to list all the options\n"
    (body <$> get s "/api") `shouldSatisfy'` B.isInfixOf "CSCLI API Reference"
  where
    shouldSatisfy' action p = action >>= (`shouldSatisfy` p)
