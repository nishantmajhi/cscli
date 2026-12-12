{-# LANGUAGE OverloadedStrings #-}

module RouterSpec (spec) where

import Test.Hspec

import Cscli.Api.Router

spec :: Spec
spec = describe "parseRoute" $ do
  it "trims the slashes and drops a query string" $ do
    routeUri (parseRoute "/list/php/?x=1") `shouldBe` "list/php"
    routeSegments (parseRoute "//list/php//") `shouldBe` ["list", "php"]

  it "has an empty uri for the root" $ do
    routeUri (parseRoute "/") `shouldBe` ""
    routeUri (parseRoute "") `shouldBe` ""
    routeUri (parseRoute "/?a=b") `shouldBe` ""

  it "splits on the raw slashes" $
    routeSegments (parseRoute "/view/php/factorial.php") `shouldBe` ["view", "php", "factorial.php"]

  it "percent-decodes each segment" $ do
    routeSegments (parseRoute "/list/c%23") `shouldBe` ["list", "c#"]
    routeSegments (parseRoute "/list/c%2B%2B") `shouldBe` ["list", "c++"]
    routeSegments (parseRoute "/list/caf%C3%A9") `shouldBe` ["list", "caf\xC3\xA9"]

  it "keeps a plus sign a plus sign, not a space" $
    routeSegments (parseRoute "/list/c++") `shouldBe` ["list", "c++"]

  it "does not let a decoded slash create a new segment" $
    routeSegments (parseRoute "/view/..%2F..%2Fsecret.txt") `shouldBe` ["view", "../../secret.txt"]

  it "keeps the uri encoded, for echoing back" $
    routeUri (parseRoute "/nope%20here") `shouldBe` "nope%20here"

  it "treats an absent or empty segment as absent" $ do
    segment 1 (parseRoute "/list") `shouldBe` Nothing
    segment 1 (parseRoute "/list/") `shouldBe` Nothing
    segment 1 (parseRoute "/list//php") `shouldBe` Nothing
    segment 2 (parseRoute "/list/php") `shouldBe` Nothing

  it "does not treat a segment named 0 as absent" $
    segment 1 (parseRoute "/list/0") `shouldBe` Just "0"
