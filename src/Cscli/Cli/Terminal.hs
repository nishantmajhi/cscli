{-# LANGUAGE OverloadedStrings #-}

-- | Where output goes and how it looks.
--
-- The rules here are the ones clig.dev sets out, in one place so the
-- commands do not each reinvent them:
--
-- * The result goes to stdout. Everything else (errors, warnings, progress,
--   confirmations, suggestions) goes to stderr.
-- * Each stream is checked separately for being a terminal. Colour, the
--   pager and the progress line are for people and only appear on a
--   terminal.
-- * Colour is off when @NO_COLOR@ or @CSCLI_NO_COLOR@ is set and not empty,
--   when @TERM@ is @dumb@, and with @--no-color@.
-- * @--quiet@ hides what is not essential. It never hides the result or an
--   error.
-- * Prompts only happen when stdin and stderr are both terminals and
--   @--no-input@ was not given.
module Cscli.Cli.Terminal
  ( Terminal (..)
  , detectTerminal
  , Ui (..)
  , mkUi
  , lookupEnv'
  , putResult
  , putResultLine
  , putError
  , putNote
  , putVerbose
  , bold
  , confirm
  , withProgress
  , page
  ) where

import Control.Concurrent (forkIO, killThread, threadDelay)
import Control.Concurrent.MVar
import Control.Exception (IOException, finally, try)
import Control.Monad (unless, when)
import qualified Data.ByteString as B
import Data.Char (isSpace, toLower)
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.Encoding as TE
import System.Directory (findExecutable)
import System.Environment (getEnvironment)
import System.Exit (ExitCode (..))
import System.IO
import System.Process

-- | The three standard streams, whether each is a terminal, and the
-- environment. Tests build one of these by hand.
data Terminal = Terminal
  { termIn :: Handle
  , termOut :: Handle
  , termErr :: Handle
  , inIsTty :: Bool
  , outIsTty :: Bool
  , errIsTty :: Bool
  , termEnv :: [(String, String)]
  }

detectTerminal :: IO Terminal
detectTerminal =
  Terminal stdin stdout stderr
    <$> hIsTerminalDevice stdin
    <*> hIsTerminalDevice stdout
    <*> hIsTerminalDevice stderr
    <*> getEnvironment

-- | An environment variable that is set and not empty.
lookupEnv' :: Terminal -> String -> Maybe String
lookupEnv' term name = case lookup name (termEnv term) of
  Just v | not (all isSpace v) -> Just v
  _ -> Nothing

-- | The terminal plus what the user asked for.
data Ui = Ui
  { uiTerm :: Terminal
  , uiQuiet :: Bool
  , uiVerbose :: Bool
  , uiColorOut :: Bool
  , uiColorErr :: Bool
  , uiInteractive :: Bool
  }

-- | Decide colour and interactivity: quiet, verbose, --no-color, --no-input.
mkUi :: Terminal -> Bool -> Bool -> Bool -> Bool -> Ui
mkUi term quiet verbose noColor noInput =
  Ui
    { uiTerm = term
    , uiQuiet = quiet
    , uiVerbose = verbose && not quiet
    , uiColorOut = colour (outIsTty term)
    , uiColorErr = colour (errIsTty term)
    , uiInteractive = not noInput && inIsTty term && errIsTty term
    }
  where
    colour tty =
      tty
        && not noColor
        && lookupEnv' term "NO_COLOR" == Nothing
        && lookupEnv' term "CSCLI_NO_COLOR" == Nothing
        && fmap (map toLower) (lookup "TERM" (termEnv term)) /= Just "dumb"

-- | Bytes of the result, exactly as given.
putResult :: Ui -> B.ByteString -> IO ()
putResult ui bytes = do
  let h = termOut (uiTerm ui)
  hSetBinaryMode h True
  B.hPut h bytes
  hFlush h

putResultLine :: Ui -> Text -> IO ()
putResultLine ui line = putResult ui (TE.encodeUtf8 line <> "\n")

-- | An error, with lines after it saying what to do next. Never hidden.
putError :: Ui -> Text -> [Text] -> IO ()
putError ui message hints = do
  let label = if uiColorErr ui then "\ESC[1;31mError:\ESC[0m " else "Error: "
  errText ui (label <> message <> "\n" <> T.concat [h <> "\n" | h <- hints])

-- | A message that is not the result: hidden by --quiet.
putNote :: Ui -> Text -> IO ()
putNote ui message = unless (uiQuiet ui) (errText ui (message <> "\n"))

-- | Detail only shown with --verbose.
putVerbose :: Ui -> Text -> IO ()
putVerbose ui message = when (uiVerbose ui) (errText ui (message <> "\n"))

errText :: Ui -> Text -> IO ()
errText ui t = do
  let h = termErr (uiTerm ui)
  B.hPut h (TE.encodeUtf8 t)
  hFlush h

-- | Bold, when stdout has colour.
bold :: Ui -> Text -> Text
bold ui t
  | uiColorOut ui = "\ESC[1m" <> t <> "\ESC[0m"
  | otherwise = t

-- | Ask a yes/no question on stderr. The default, on a bare Enter or the end
-- of input, is no. Only call this when 'uiInteractive' holds.
confirm :: Ui -> Text -> IO Bool
confirm ui question = do
  errText ui (question <> " [y/N] ")
  answer <- try (hGetLine (termIn (uiTerm ui))) :: IO (Either IOException String)
  pure $ case answer of
    Right a -> map toLower (trim a) `elem` ["y", "yes"]
    Left _ -> False
  where
    trim = reverse . dropWhile isSpace . reverse . dropWhile isSpace

-- | Run an action, and if it is still running after a moment, say what it
-- is waiting for on stderr. The line is erased again when the action ends,
-- so nothing is left behind. Only on a terminal, and not under --quiet.
withProgress :: Ui -> Text -> IO a -> IO a
withProgress ui message action
  | uiQuiet ui || not (errIsTty (uiTerm ui)) || dumb = action
  | otherwise = do
      shown <- newMVar False
      thread <- forkIO $ do
        threadDelay 250000
        modifyMVar_ shown $ \_ -> errText ui (message <> "\x2026") >> pure True
      action `finally` do
        killThread thread
        wasShown <- takeMVar shown
        when wasShown (errText ui "\r\ESC[K")
  where
    dumb = fmap (map toLower) (lookup "TERM" (termEnv (uiTerm ui))) == Just "dumb"

-- | Show text through a pager when stdout is a terminal, or write it
-- straight out otherwise. The pager is @CSCLI_PAGER@, then @PAGER@, then
-- @less -FIRX@, which does not page what fits on one screen. If the pager
-- cannot be started the text is written directly, so nothing is lost.
page :: Ui -> Bool -> B.ByteString -> IO ()
page ui noPager bytes
  | noPager || not (outIsTty term) = putResult ui bytes
  | otherwise = case words command of
      [] -> putResult ui bytes
      ["cat"] -> putResult ui bytes
      (program : _) -> do
        found <- findExecutable program
        case found of
          Nothing -> putResult ui bytes
          Just _ -> do
            ok <- runPager
            unless ok (putResult ui bytes)
  where
    term = uiTerm ui
    command =
      fromMaybe "less -FIRX" $
        case lookup "CSCLI_PAGER" (termEnv term) of
          Just v -> Just v -- set but empty means no pager
          Nothing -> lookup "PAGER" (termEnv term)

    runPager = do
      started <- try (createProcess (shell command) {std_in = CreatePipe, delegate_ctlc = True})
      case started :: Either IOException (Maybe Handle, Maybe Handle, Maybe Handle, ProcessHandle) of
        Left _ -> pure False
        Right (Just pipe, _, _, process) -> do
          hSetBinaryMode pipe True
          -- The pager may be quit before it has read everything; that is
          -- the user's choice, not an error.
          _ <- try (B.hPut pipe bytes >> hClose pipe) :: IO (Either IOException ())
          code <- waitForProcess process
          pure (code /= ExitFailure 127)
        Right _ -> pure False
