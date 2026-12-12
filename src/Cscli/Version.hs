-- | The version, from the cabal file, so there is one place to change it.
module Cscli.Version (versionString) where

import Data.Version (showVersion)
import qualified Paths_cscli

versionString :: String
versionString = showVersion Paths_cscli.version
