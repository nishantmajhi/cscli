{-# LANGUAGE OverloadedStrings #-}

module CatalogSpec (spec) where

import qualified Data.ByteString as B
import System.FilePath ((</>))
import Test.Hspec

import Cscli.Catalog
import Cscli.Catalog.Builtin
import Fixture

spec :: Spec
spec = do
  describe "directoryCatalog" $ around withApiTree $ do
    it "lists the directories under the root as languages, sorted, hidden ones left out" $ \src -> do
      catalogLanguages (directoryCatalog src) `shouldReturn` ["alpha", "beta", "c#", "c++", "empty"]

    it "lists the regular files in a language as programs, sorted, dotfiles left out" $ \src -> do
      let c = directoryCatalog src
      catalogPrograms c "alpha" `shouldReturn` Just ["one.txt"]
      catalogPrograms c "beta" `shouldReturn` Just ["Makefile", "one.txt", "two.txt"]
      catalogPrograms c "empty" `shouldReturn` Just []

    it "refuses a language that is not in its own listing" $ \src -> do
      let c = directoryCatalog src
      mapM_
        (\name -> catalogPrograms c name `shouldReturn` Nothing)
        ["gamma", "..", ".", "", "../src/alpha", "alpha/", "alpha/..", ".git", "src", "ALPHA", "alpha ", "alpha."]

    it "never reads anything outside the tree, whatever the names" $ \src -> do
      let c = directoryCatalog src
          attempts =
            [ ("..", "secret.txt")
            , ("alpha", "../../secret.txt")
            , ("alpha", "../beta/two.txt")
            , ("alpha", ".hidden")
            , ("alpha", "")
            , ("alpha", ".")
            , ("alpha", "one.txt\0")
            , ("alpha\0", "one.txt")
            , (".git", "config")
            ]
      mapM_ (\(l, p) -> catalogRead c l p `shouldReturn` Missing) attempts
      mapM_ (\p -> findProgram c p `shouldReturn` Missing) ["../secret.txt", "../../secret.txt", ".hidden", "config"]

    it "reads a program and says which language it is in" $ \src -> do
      catalogRead (directoryCatalog src) "c#" "sharp.cs" `shouldReturn` Found "c#" "sharp\n"
      catalogRead (directoryCatalog src) "beta" "Makefile" `shouldReturn` Found "beta" "all:\n"

    it "refuses a program that exists, but in another language" $ \src -> do
      catalogRead (directoryCatalog src) "alpha" "two.txt" `shouldReturn` Missing

    it "finds a bare program name in the first language that has it, in sorted order" $ \src -> do
      let c = directoryCatalog src
      findProgram c "one.txt" `shouldReturn` Found "alpha" "alpha one\n"
      findProgram c "two.txt" `shouldReturn` Found "beta" "beta two\n"
      findProgram c "nope.txt" `shouldReturn` Missing

    it "names every language a program is in" $ \src -> do
      languagesContaining (directoryCatalog src) "one.txt" `shouldReturn` ["alpha", "beta"]

    it "takes the root with or without a trailing separator" $ \src -> do
      catalogLanguages (directoryCatalog (src ++ "/")) `shouldReturn` ["alpha", "beta", "c#", "c++", "empty"]

    it "sees a new language and a new program without being rebuilt" $ \src -> do
      let c = directoryCatalog src
      writeTree src [("delta/new.txt", "new\n")]
      catalogRead c "delta" "new.txt" `shouldReturn` Found "delta" "new\n"

    it "refuses a file over the size limit without reading it, and serves one at the limit" $ \src -> do
      let c = directoryCatalog src
          limit = fromIntegral maxFileBytes
      writeTree src [("big/over.txt", B.replicate (limit + 1) 0x61), ("big/at.txt", B.replicate limit 0x61)]
      catalogRead c "big" "over.txt" `shouldReturn` TooLarge (maxFileBytes + 1)
      result <- catalogRead c "big" "at.txt"
      fmap B.length (contentsOf result) `shouldBe` Just limit

  describe "directoryCatalog with a root that does not exist" $
    it "has no languages, rather than failing" $ do
      let c = directoryCatalog ("/nonexistent" </> "cscli-test-root")
      catalogLanguages c `shouldReturn` []
      catalogPrograms c "php" `shouldReturn` Nothing
      findProgram c "x" `shouldReturn` Missing

  describe "memoryCatalog" $ do
    let c = memoryCatalog "test" [("b", [("x.txt", "bx"), (".hidden", "no")]), ("a", [("x.txt", "ax")]), (".git", [("config", "no")])]

    it "lists and reads like the directory catalog, hidden names left out" $ do
      catalogLanguages c `shouldReturn` ["a", "b"]
      catalogPrograms c "b" `shouldReturn` Just ["x.txt"]
      catalogRead c "b" ".hidden" `shouldReturn` Missing
      findProgram c "x.txt" `shouldReturn` Found "a" "ax"

  describe "builtinCatalog" $ do
    it "has the languages from programs/, the original nine among them" $ do
      languages <- catalogLanguages builtinCatalog
      languages `shouldSatisfy` \ls -> all (`elem` ls) ["c", "c#", "c++", "fortran", "java", "javascript", "php", "prolog", "python"]

    it "serves the same bytes as the directory it was built from" $ do
      result <- catalogRead builtinCatalog "php" "factorial.php"
      onDisk <- B.readFile ("programs" </> "php" </> "factorial.php")
      result `shouldBe` Found "php" onDisk

    it "matches programs/ on disk program for program" $ do
      let disk = directoryCatalog "programs"
      languages <- catalogLanguages disk
      catalogLanguages builtinCatalog `shouldReturn` languages
      mapM_ (\l -> catalogPrograms builtinCatalog l `shouldReturn'` catalogPrograms disk l) languages
      -- and the bytes, file for file
      mapM_
        ( \l -> do
            Just names <- catalogPrograms disk l
            mapM_ (\n -> catalogRead builtinCatalog l n `shouldReturn'` catalogRead disk l n) names
        )
        languages
  where
    contentsOf (Found _ bytes) = Just bytes
    contentsOf _ = Nothing
    shouldReturn' a b = b >>= shouldReturn a
