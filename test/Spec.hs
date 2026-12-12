module Main (main) where

import Test.Hspec

import qualified CatalogSpec
import qualified CliSpec
import qualified ClientSpec
import qualified DispatchSpec
import qualified ExecutableSpec
import qualified RouterSpec
import qualified ServerSpec

main :: IO ()
main = hspec $ do
  describe "Catalog" CatalogSpec.spec
  describe "Router" RouterSpec.spec
  describe "Dispatch" DispatchSpec.spec
  describe "Server" ServerSpec.spec
  describe "Client" ClientSpec.spec
  describe "Cli" CliSpec.spec
  describe "Executable" ExecutableSpec.spec
