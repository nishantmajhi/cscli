{-# LANGUAGE TemplateHaskell #-}
-- Always recompiled: file-embed only tracks files that already existed, so a
-- program added under programs/ would otherwise not reach the executable.
{-# OPTIONS_GHC -fforce-recomp #-}

-- | The programs under @programs/@, compiled into the executable.
--
-- This is what @cscli serve@ serves unless @--root@ names a directory, and it
-- is why the executable is one file with nothing to install beside it. The
-- tree is read when this module is compiled: after adding a program, rebuild
-- (or serve the directory with @--root programs@ while working on it).
module Cscli.Catalog.Builtin
  ( builtinCatalog
  , builtinTree
  ) where

import qualified Data.ByteString as B
import Data.FileEmbed (embedDir, makeRelativeToProject)
import Data.List (sortOn)
import System.FilePath (splitDirectories)

import Cscli.Catalog
import Cscli.Name

-- | The embedded tree, as (language, [(program, contents)]).
builtinTree :: [(Name, [(Name, B.ByteString)])]
builtinTree =
  group
    [ (fromString language, (fromString program, contents))
    | (path, contents) <- files
    , [language, program] <- [splitDirectories path]
    ]
  where
    files :: [(FilePath, B.ByteString)]
    files = $(makeRelativeToProject "programs" >>= embedDir)

    group pairs =
      [ (language, [p | (l, p) <- pairs, l == language])
      | language <- uniq (sortOn id (map fst pairs))
      ]

    uniq (a : b : rest) | a == b = uniq (b : rest)
    uniq (a : rest) = a : uniq rest
    uniq [] = []

builtinCatalog :: Catalog
builtinCatalog = memoryCatalog "built-in" builtinTree
