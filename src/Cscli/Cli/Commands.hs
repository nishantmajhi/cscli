{-# LANGUAGE MultiWayIf #-}
{-# LANGUAGE OverloadedStrings #-}

-- | What each subcommand does, given a parsed command line.
module Cscli.Cli.Commands
  ( runCommand
  , exitNotFound
  , exitUnreachable
  , exitUsage
  , exitInterrupted
  , suggestions
  , defaultApiUrl
  ) where

import Control.Exception (AsyncException (UserInterrupt), IOException, bracketOnError, catch, throwIO, try)
import Control.Monad (forM_, unless, void, when)
import Data.Aeson ((.=))
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.Encode.Pretty as Pretty
import qualified Data.ByteString as B
import qualified Data.ByteString.Char8 as BC
import qualified Data.ByteString.Lazy as BL
import Data.Char (toLower)
import Data.List (isPrefixOf, sortOn)
import Data.Maybe (fromMaybe)
import Data.Monoid (Any (..), Last (..))
import Data.Text (Text)
import qualified Data.Text as T
import System.Directory (doesDirectoryExist, doesFileExist, removeFile, renameFile)
import System.Exit (ExitCode (..))
import System.FilePath (takeDirectory)
import System.IO (hClose, openBinaryTempFileWithDefaultPermissions)
import System.IO.Error (ioeGetErrorString, isDoesNotExistError, isPermissionError)
import Text.Read (readMaybe)

import Cscli.Api.Server
import Cscli.Catalog
import Cscli.Catalog.Builtin
import Cscli.Cli.Options
import Cscli.Cli.Terminal
import Cscli.Client
import Cscli.Name

exitUsage, exitNotFound, exitUnreachable, exitInterrupted :: ExitCode
exitUsage = ExitFailure 2
exitNotFound = ExitFailure 3
exitUnreachable = ExitFailure 4
exitInterrupted = ExitFailure 130

failure :: ExitCode
failure = ExitFailure 1

defaultApiUrl :: String
defaultApiUrl = "http://localhost:6300"

runCommand :: Ui -> Global -> Command -> IO ExitCode
runCommand ui g cmd = case cmd of
  Languages -> withClient ui g (languagesCommand ui g)
  Programs language -> do
    name <- encodeFs language
    if B.null name
      then usageError ui "LANGUAGE must not be empty." ["Run 'cscli languages' to see the language names."]
      else withClient ui g (programsCommand ui g name)
  View opts -> do
    program <- encodeFs (viewProgram opts)
    language <- traverse encodeFs (viewLanguage opts)
    let language' = case language of
          Just l | not (B.null l) -> Just l
          _ -> Nothing -- an empty --language means none, so scripts can pass "$VAR"
    if B.null program
      then usageError ui "PROGRAM must not be empty." ["Run 'cscli programs LANGUAGE' to see the program names."]
      else viewCommand ui g opts program language'
  Serve opts -> serveCommand ui opts
  Help _ -> pure ExitSuccess -- handled before this point, in "Cscli.Cli"

usageError :: Ui -> Text -> [Text] -> IO ExitCode
usageError ui message hints = putError ui message hints >> pure exitUsage

-- Talking to the API ---------------------------------------------------------

-- | Build a client from --api-url / CSCLI_API_URL and --timeout /
-- CSCLI_TIMEOUT, in that order of precedence, and run a command with it.
withClient :: Ui -> Global -> (Client -> IO ExitCode) -> IO ExitCode
withClient ui g k = case timeoutSetting of
  Left bad -> usageError ui ("'" <> T.pack bad <> "' is not a number of seconds.") ["Give --timeout or CSCLI_TIMEOUT a whole number above zero, e.g. --timeout 30."]
  Right seconds -> do
    made <- newClient (ClientConfig url seconds)
    case made of
      Left e -> apiFailure ui url e
      Right client -> k client
  where
    term = uiTerm ui
    url = fromMaybe defaultApiUrl (getLast (gApiUrl g) `orElse` lookupEnv' term "CSCLI_API_URL")
    timeoutSetting = case getLast (gTimeout g) of
      Just n | n > 0 -> Right n
      Just n -> Left (show n)
      Nothing -> case lookupEnv' term "CSCLI_TIMEOUT" of
        Nothing -> Right 10
        Just v -> case readMaybe v of
          Just n | n > (0 :: Int) -> Right n
          _ -> Left v

orElse :: Maybe a -> Maybe a -> Maybe a
orElse (Just a) _ = Just a
orElse Nothing b = b

-- | Make a request, saying what it is waiting for if it takes a while.
fetch :: Ui -> Client -> [Name] -> IO a -> IO a
fetch ui client segments action = do
  let url = T.pack (requestUrl (clientBaseUrl client) segments)
  putVerbose ui ("GET " <> url)
  withProgress ui ("Fetching " <> url) action

-- | Report a failure that is not a 404, and choose the exit code.
apiFailure :: Ui -> String -> ApiError -> IO ExitCode
apiFailure ui base e = case e of
  InvalidUrl url -> do
    putError ui ("'" <> T.pack url <> "' is not a usable API URL.") ["Give --api-url or CSCLI_API_URL an http:// or https:// URL."]
    pure exitUsage
  Unreachable _ reason -> do
    putVerbose ui (T.pack reason)
    putError ui ("Could not reach the cscli API at " <> T.pack base <> ".")
      [ "Is the server running? Start one with 'cscli serve', or point --api-url"
      , "or CSCLI_API_URL at another."
      ]
    pure exitUnreachable
  TimedOut _ seconds -> do
    putError ui ("The cscli API at " <> T.pack base <> " did not answer within " <> T.pack (show seconds) <> " seconds.")
      ["Try again, or allow longer with --timeout."]
    pure exitUnreachable
  NotFound message hint -> do
    putError ui message (maybe [] pure hint)
    pure exitNotFound
  ServerError code message hint -> do
    putError ui message (maybe [] pure hint ++ ["(The server answered HTTP " <> T.pack (show code) <> ".)"])
    pure failure
  BadResponse why -> do
    putError ui ("The server at " <> T.pack base <> " did not answer like a cscli API: " <> T.pack why <> ".")
      ["Check --api-url or CSCLI_API_URL."]
    pure failure

-- languages ------------------------------------------------------------------

languagesCommand :: Ui -> Global -> Client -> IO ExitCode
languagesCommand ui g client = do
  result <- fetch ui client ["languages"] (fetchLanguages client)
  case result of
    Left e -> apiFailure ui (clientBaseUrl client) e
    Right languages -> do
      if getAny (gJson g)
        then putJson ui (Aeson.object ["languages" .= map nameText languages])
        else do
          printList ui g "Supported languages" languages
          when (null languages) (putNote ui "The server has no languages.")
          when (human ui g && not (null languages)) $
            putNote ui "Run 'cscli programs LANGUAGE' to see the programs in one."
      pure ExitSuccess

-- programs -------------------------------------------------------------------

programsCommand :: Ui -> Global -> Name -> Client -> IO ExitCode
programsCommand ui g language client = do
  result <- fetch ui client ["list", language] (fetchPrograms client language)
  case result of
    Left (NotFound message _) -> do
      known <- either (const []) id <$> fetchLanguages client
      putError ui message (didYouMean language known ++ ["Run 'cscli languages' to see the language names."])
      pure exitNotFound
    Left e -> apiFailure ui (clientBaseUrl client) e
    Right programs -> do
      if getAny (gJson g)
        then putJson ui (Aeson.object ["language" .= nameText language, "programs" .= map nameText programs])
        else do
          printList ui g ("Programs in " <> nameText language) programs
          when (null programs) $ putNote ui ("No programs found for '" <> nameText language <> "'.")
          when (human ui g && not (null programs)) $
            putNote ui "Run 'cscli view PROGRAM' to print one."
      pure ExitSuccess

-- view -----------------------------------------------------------------------

viewCommand :: Ui -> Global -> ViewOptions -> Name -> Maybe Name -> IO ExitCode
viewCommand ui g opts program language = do
  -- Settle where the output goes before asking the network anything, so a
  -- refusal to overwrite costs nothing and a prompt comes straight away.
  target <- case viewOutput opts of
    Nothing -> pure (Right Nothing)
    Just "-" -> pure (Right Nothing)
    Just path -> fmap Just <$> checkTarget ui (viewForce opts) path
  case target of
    Left code -> pure code
    Right file -> withClient ui g $ \client -> do
      let segments = ["view"] ++ maybe [] pure language ++ [program]
      result <- fetch ui client segments (fetchProgram client language program)
      case result of
        Left (NotFound message _) -> do
          hints <- case language of
            Just l -> do
              known <- either (const []) id <$> fetchPrograms client l
              pure (didYouMean program known ++ ["Run 'cscli programs " <> nameText l <> "' to see the programs in " <> nameText l <> "."])
            Nothing ->
              pure ["Run 'cscli programs LANGUAGE' to see what a language has."]
          putError ui message hints
          pure exitNotFound
        Left e -> apiFailure ui (clientBaseUrl client) e
        Right viewed -> do
          forM_ (viewedLanguage viewed) $ \l -> putVerbose ui ("Found in " <> nameText l <> ".")
          let bytes
                | getAny (gJson g) = jsonBytes (viewJson program viewed)
                | otherwise = viewedSource viewed
          case file of
            Nothing
              | getAny (gJson g) -> putResult ui bytes >> pure ExitSuccess
              | otherwise -> page ui (viewNoPager opts) bytes >> pure ExitSuccess
            Just path -> saveTo ui path program viewed bytes

viewJson :: Name -> Viewed -> Aeson.Value
viewJson program viewed =
  Aeson.object
    [ "program" .= nameText program
    , "language" .= fmap nameText (viewedLanguage viewed)
    , "source" .= nameText (viewedSource viewed)
    ]

-- | May the output go to this path? Asks when it exists and there is a
-- terminal to ask on; refuses, and says how to insist, when there is not.
checkTarget :: Ui -> Bool -> FilePath -> IO (Either ExitCode FilePath)
checkTarget ui force path = do
  isDir <- doesDirectoryExist path
  exists <- doesFileExist path
  if
    | isDir -> do
        putError ui ("'" <> T.pack path <> "' is a directory.") ["Give --output the name of a file to write, e.g. -o " <> T.pack path <> "/factorial.php."]
        pure (Left failure)
    | not exists || force -> pure (Right path)
    | uiInteractive ui -> do
        yes <- confirm ui ("'" <> T.pack path <> "' already exists. Overwrite it?")
        if yes
          then pure (Right path)
          else do
            putNote ui ("Left '" <> T.pack path <> "' as it was.")
            pure (Left failure)
    | otherwise -> do
        putError ui ("'" <> T.pack path <> "' already exists.") ["Pass --force to overwrite it."]
        pure (Left failure)

-- | Write the file in one step: to a temporary file beside it, then renamed
-- over it. An interrupted run leaves either the old file or the new one,
-- never half of either.
saveTo :: Ui -> FilePath -> Name -> Viewed -> B.ByteString -> IO ExitCode
saveTo ui path program viewed bytes = do
  written <- try (writeAtomically path bytes)
  case written of
    Left e -> do
      dirExists <- doesDirectoryExist dir
      putError ui ("Could not write to '" <> T.pack path <> "'.") [writeHint dirExists e]
      pure failure
    Right () -> do
      let from = maybe "" (\l -> " (" <> nameText l <> ")") (viewedLanguage viewed)
      putNote ui ("Saved " <> nameText program <> from <> " to " <> T.pack path <> ".")
      pure ExitSuccess
  where
    dir = case takeDirectory path of "" -> "."; d -> d
    -- Windows reports a missing directory as "invalid argument", so the
    -- directory is checked rather than trusting the error alone.
    writeHint dirExists e
      | isDoesNotExistError e || not dirExists = "The directory '" <> T.pack dir <> "' does not exist. Create it first, or write somewhere else."
      | isPermissionError e = "Permission denied. You might need to make '" <> T.pack dir <> "' writable."
      | otherwise = T.pack (ioeGetErrorString e)

writeAtomically :: FilePath -> B.ByteString -> IO ()
writeAtomically path bytes = do
  let dir = case takeDirectory path of "" -> "."; d -> d
  bracketOnError
    (openBinaryTempFileWithDefaultPermissions dir ".cscli-download")
    (\(tmp, h) -> hClose h >> void (try (removeFile tmp) :: IO (Either IOException ())))
    (\(tmp, h) -> B.hPut h bytes >> hClose h >> renameFile tmp path)

-- serve ----------------------------------------------------------------------

serveCommand :: Ui -> ServeOptions -> IO ExitCode
serveCommand ui opts = case portSetting of
  Left bad -> usageError ui ("'" <> T.pack bad <> "' is not a port number.") ["Give --port or CSCLI_PORT a number from 1 to 65535."]
  Right port -> do
    found <- traverse checkRoot root
    case found of
      Just (Left code) -> pure code
      _ -> do
        let catalog = maybe builtinCatalog directoryCatalog root
            origin = maybe "the built-in programs" (\r -> "'" <> T.pack r <> "'") root
            url = "http://" <> T.pack host <> ":" <> T.pack (show port)
        count <- length <$> catalogLanguages catalog
        let ready = do
              putNote ui ("Serving " <> T.pack (show count) <> " languages from " <> origin <> " at " <> url)
              putNote ui "Press Ctrl-C to stop."
            logLine method path status =
              putVerbose ui (nameText method <> " " <> nameText path <> " " <> T.pack (show status))
        served <- try (runServer (ServerConfig host port ready logLine) catalog)
          `catch` \e -> case e of
            UserInterrupt -> putNote ui "Stopped." >> throwIO e
            _ -> throwIO e
        case served of
          Left err -> do
            putError ui ("Could not listen on " <> T.pack host <> ":" <> T.pack (show port) <> ": " <> T.pack (ioeGetErrorString err) <> ".")
              ["Is something else using that port? Pick another with --port."]
            pure failure
          Right () -> pure ExitSuccess
  where
    term = uiTerm ui
    host = fromMaybe "localhost" (serveHost opts `orElse` lookupEnv' term "CSCLI_HOST")
    root = serveRoot opts `orElse` lookupEnv' term "CSCLI_ROOT"
    portSetting = case servePort opts of
      Just p | p >= 1 && p <= 65535 -> Right p
      Just p -> Left (show p)
      Nothing -> case lookupEnv' term "CSCLI_PORT" of
        Nothing -> Right 6300
        Just v -> case readMaybe v of
          Just p | p >= 1 && p <= (65535 :: Int) -> Right p
          _ -> Left v
    checkRoot dir = do
      ok <- doesDirectoryExist dir
      if ok
        then pure (Right dir)
        else do
          putError ui ("'" <> T.pack dir <> "' is not a directory.") ["Give --root a directory with one subdirectory per language."]
          pure (Left exitUsage)

-- Output ---------------------------------------------------------------------

-- | Whether the result is being read by a person: stdout is a terminal and
-- neither --plain nor --json was asked for.
human :: Ui -> Global -> Bool
human ui g = outIsTty (uiTerm ui) && not (getAny (gPlain g)) && not (getAny (gJson g))

-- | A list: a heading and indented names for a person, one name per line for
-- anything else, so @grep@ and @while read@ get exactly the names.
printList :: Ui -> Global -> Text -> [Name] -> IO ()
printList ui g heading names
  | human ui g = unless (null names) $ do
      putResultLine ui (bold ui heading)
      putResult ui (B.concat ["  " <> n <> "\n" | n <- names])
  | otherwise = putResult ui (B.concat [n <> "\n" | n <- names])

putJson :: Ui -> Aeson.Value -> IO ()
putJson ui = putResult ui . jsonBytes

jsonBytes :: Aeson.Value -> B.ByteString
jsonBytes v = BL.toStrict (Pretty.encodePretty' config v) <> "\n"
  where
    config = Pretty.defConfig {Pretty.confIndent = Pretty.Spaces 2, Pretty.confCompare = compare}

-- Suggestions ----------------------------------------------------------------

didYouMean :: Name -> [Name] -> [Text]
didYouMean name known = case suggestions name known of
  [] -> []
  [one] -> ["Did you mean '" <> nameText one <> "'?"]
  many -> ["Did you mean one of: " <> T.intercalate ", " ["'" <> nameText s <> "'" | s <- many] <> "?"]

-- | Names close to a mistyped one: the same ignoring case, a couple of
-- edits away, or starting with what was typed before its extension
-- (@fact.py@ finds @factorial.py@). At most three, closest first.
suggestions :: Name -> [Name] -> [Name]
suggestions name known =
  take 3 . map snd . sortOn fst $
    [ (d, k)
    | k <- known
    , k /= name
    , let d = score (lower k)
    , d <= limit + 1
    ]
  where
    lower = map toLower . BC.unpack
    typed = lower name
    stem = takeWhile (/= '.') typed
    limit = if length typed <= 3 then 1 else 2
    score k
      | distance typed k <= limit = distance typed k
      | length stem >= 3 && stem `isPrefixOf` k && extension typed == extension k = limit + 1
      | otherwise = maxBound
    extension = reverse . takeWhile (/= '.') . reverse

-- | Levenshtein distance.
distance :: String -> String -> Int
distance a b = last (foldl step [0 .. length a] b)
  where
    step prev@(p : ps) c = scanl compute (p + 1) (zip3 a prev ps)
      where
        compute left (ac, diag, up) = minimum [up + 1, left + 1, diag + if ac == c then 0 else 1]
    step [] _ = []
