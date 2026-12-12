-- | The tree of programs: which languages exist, which programs are in each,
-- and what is in a given program.
--
-- Every name a catalog is asked about arrived in a URL. The one rule, carried
-- over unchanged from the PHP @Catalog@ class, is that no filesystem path is
-- ever built out of a caller's name. A name is looked up in a directory
-- listing the catalog read itself, and the path is built from the listing's
-- own entry. There is no check for @..@, no canonicalisation and no list of
-- forbidden characters: those all try to describe the set of bad names, and
-- the set of good names is a few directory reads away.
module Cscli.Catalog
  ( Catalog (..)
  , ReadResult (..)
  , maxFileBytes
  , hasLanguage
  , findProgram
  , languagesContaining
  , directoryCatalog
  , memoryCatalog
  , isHidden
  ) where

import Control.Exception (IOException, try)
import Control.Monad (filterM, forM)
import qualified Data.ByteString as B
import Data.List (sortOn)
import qualified Data.Map.Strict as Map
import System.Directory (doesDirectoryExist, doesFileExist, getFileSize, listDirectory)
import System.FilePath ((</>))

import Cscli.Name

-- | What reading one program produced.
data ReadResult
  = Found Name B.ByteString
    -- ^ the language it was found in, and its contents
  | Missing
  | TooLarge Integer
    -- ^ its size in bytes, which is over 'maxFileBytes'
  | Unreadable
    -- ^ it is listed but could not be read: the server's fault
  deriving (Eq, Show)

-- | A source of programs. 'directoryCatalog' reads a directory on disk;
-- 'memoryCatalog' serves a fixed tree, such as the one built into the
-- executable.
data Catalog = Catalog
  { catalogOrigin :: String
    -- ^ where the programs come from, for people: a path, or "built-in"
  , catalogLanguages :: IO [Name]
    -- ^ the languages, sorted bytewise
  , catalogPrograms :: Name -> IO (Maybe [Name])
    -- ^ the programs in a language, sorted, or 'Nothing' if there is no such
    -- language
  , catalogRead :: Name -> Name -> IO ReadResult
    -- ^ one program in one language
  }

-- | Refuse to serve anything larger than this, in bytes.
--
-- Everything in the tree is a few kilobytes of teaching code. The guard is
-- here because a response is built in memory, so one large file dropped into
-- the tree by accident would otherwise be read whole for every request.
maxFileBytes :: Integer
maxFileBytes = 1048576

-- | Whether a language exists, by exact name.
hasLanguage :: Catalog -> Name -> IO Bool
hasLanguage catalog language = elem language <$> catalogLanguages catalog

-- | A program found by name alone, searching the languages in sorted order.
-- The first language that has a file of that name answers.
findProgram :: Catalog -> Name -> IO ReadResult
findProgram catalog program = catalogLanguages catalog >>= go
  where
    go [] = pure Missing
    go (language : rest) = do
      result <- catalogRead catalog language program
      case result of
        Missing -> go rest
        _ -> pure result

-- | Every language a program name appears in, in language order.
languagesContaining :: Catalog -> Name -> IO [Name]
languagesContaining catalog program = do
  languages <- catalogLanguages catalog
  filterM has languages
  where
    has language = maybe False (elem program) <$> catalogPrograms catalog language

-- | Entries that are never listed: anything whose name begins with a dot,
-- which includes @.@ and @..@. Everything else that is a regular file is a
-- program, and everything else that is a directory is a language.
isHidden :: Name -> Bool
isHidden name = B.null name || B.head name == 0x2E

-- | The programs under a directory on disk, one subdirectory per language.
--
-- Nothing is cached: adding a directory or a file shows up on the next
-- request, as it did in PHP.
directoryCatalog :: FilePath -> Catalog
directoryCatalog root =
  Catalog
    { catalogOrigin = root
    , catalogLanguages = map fst <$> languageEntries
    , catalogPrograms = \language -> fmap (map fst . snd) <$> programEntries language
    , catalogRead = readOne
    }
  where
    -- (the name as bytes, the entry exactly as the listing gave it)
    languageEntries :: IO [(Name, FilePath)]
    languageEntries = listing root doesDirectoryExist

    -- The language's directory as the listing spelled it, and its programs.
    programEntries :: Name -> IO (Maybe (FilePath, [(Name, FilePath)]))
    programEntries language = do
      languages <- languageEntries
      case lookup language languages of
        Nothing -> pure Nothing
        Just dir -> Just . (,) dir <$> listing (root </> dir) doesFileExist

    readOne language program = do
      entries <- programEntries language
      case entries of
        Nothing -> pure Missing
        Just (dir, files) -> case lookup program files of
          Nothing -> pure Missing
          Just file -> readFileCapped language (root </> dir </> file)

-- | The visible entries of a directory that pass a test, sorted by their
-- bytes. An unreadable directory has no entries: that is a deployment
-- problem, and it should not turn into an exception in the middle of a
-- response.
listing :: FilePath -> (FilePath -> IO Bool) -> IO [(Name, FilePath)]
listing dir keep = do
  found <- try (listDirectory dir) :: IO (Either IOException [FilePath])
  case found of
    Left _ -> pure []
    Right entries -> do
      named <- forM entries $ \entry -> (,) <$> encodeFs entry <*> pure entry
      kept <- filterM (\(name, entry) -> if isHidden name then pure False else keep (dir </> entry)) named
      pure (sortOn fst kept)

-- | Read a file, checking its size first so that an oversized file is never
-- read into memory.
readFileCapped :: Name -> FilePath -> IO ReadResult
readFileCapped language path = do
  size <- try (getFileSize path) :: IO (Either IOException Integer)
  case size of
    Left _ -> pure Unreadable
    Right n
      | n > maxFileBytes -> pure (TooLarge n)
      | otherwise -> do
          contents <- try (B.readFile path) :: IO (Either IOException B.ByteString)
          pure (either (const Unreadable) (Found language) contents)

-- | A fixed tree held in memory: (language, [(program, contents)]).
-- Hidden names are dropped here too, so both kinds of catalog list the same
-- things for the same tree.
memoryCatalog :: String -> [(Name, [(Name, B.ByteString)])] -> Catalog
memoryCatalog origin tree =
  Catalog
    { catalogOrigin = origin
    , catalogLanguages = pure (Map.keys languages)
    , catalogPrograms = \language -> pure (Map.keys <$> Map.lookup language languages)
    , catalogRead = \language program -> pure $
        case Map.lookup program =<< Map.lookup language languages of
          Nothing -> Missing
          Just contents
            | fromIntegral (B.length contents) > maxFileBytes ->
                TooLarge (fromIntegral (B.length contents))
            | otherwise -> Found language contents
    }
  where
    languages =
      Map.fromListWith Map.union
        [ (language, Map.fromList [p | p@(program, _) <- programs, not (isHidden program)])
        | (language, programs) <- tree
        , not (isHidden language)
        ]
