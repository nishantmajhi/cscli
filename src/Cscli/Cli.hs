-- | The command-line program: arguments in, an exit code out.
module Cscli.Cli
  ( main
  , runCli
  ) where

import Control.Exception (AsyncException (UserInterrupt), SomeException, catch, displayException, fromException, throwIO)
import Data.List (isInfixOf, isPrefixOf)
import Data.Monoid (Any (..))
import qualified Data.Text as T
import Options.Applicative
import System.Environment (getArgs)
import System.Exit (ExitCode (..), exitWith)
import System.IO (hPutStr, hSetNewlineMode, noNewlineTranslation, stderr, stdout)

import Cscli.Cli.Commands
import Cscli.Cli.Options
import Cscli.Cli.Terminal
import Cscli.Version (versionString)

main :: IO ()
main = do
  -- Lines end in LF on every platform, as the results do: without this,
  -- text written to a handle (help, --version, errors) gets CRLF on Windows.
  mapM_ (`hSetNewlineMode` noNewlineTranslation) [stdout, stderr]
  term <- detectTerminal
  args <- getArgs
  runCli term args >>= exitWith

-- | Run the program against a terminal (real, or built by a test).
runCli :: Terminal -> [String] -> IO ExitCode
runCli term args = guarded (parse args)
  where
    -- A bare "cscli" gets the short version of the help, on stderr because
    -- it is not what was asked for, and the usage exit status.
    parse [] = hPutStr (termErr term) conciseHelp >> pure exitUsage
    parse xs = case execParserPure parserPrefs parserInfo xs of
      Success (Invocation _ (Help topic)) -> parse (topic ++ ["--help"])
      Success (Invocation g cmd) ->
        runCommand (mkUi term (getAny (gQuiet g)) (getAny (gVerbose g)) (getAny (gNoColor g)) (getAny (gNoInput g))) g cmd
      Failure f -> do
        let (message, code) = renderFailure f "cscli"
        case code of
          -- --help and --version: what was asked for, so stdout.
          ExitSuccess -> putLine (termOut term) message >> pure ExitSuccess
          _ -> putLine (termErr term) (message ++ advice xs message) >> pure exitUsage
      CompletionInvoked c -> do
        script <- execCompletion c "cscli"
        hPutStr (termOut term) script
        pure ExitSuccess

    putLine h s = hPutStr h (s ++ "\n")

    -- After a parse error, say where the full help is, and if the first
    -- word was the start of a command, which one. Commands are never run
    -- from an abbreviation, because one that works today would break when a
    -- new command shares the prefix; they are only suggested.
    advice xs message
      | "Available options:" `isInfixOf` message = ""
      | otherwise = "\n" ++ prefixHint ++ "\nRun 'cscli " ++ helpTarget ++ "--help' to see the commands and options."
      where
        firstWord = take 1 [x | x <- xs, take 1 x /= "-"]
        helpTarget = case firstWord of
          [w] | w `elem` commandNames, w /= "help" -> w ++ " "
          _ -> ""
        prefixHint = case [c | w <- firstWord, w `notElem` commandNames, not (null w), c <- commandNames, w `isPrefixOf` c] of
          [c] | not ("Did you mean" `isInfixOf` message) -> "\nDid you mean 'cscli " ++ c ++ "'?"
          _ -> ""

    -- Ctrl-C ends the program at once with the conventional status. Anything
    -- else that escapes is a bug: say so plainly, and where to report it.
    guarded run =
      run `catch` \e -> case fromException e of
        Just UserInterrupt -> pure exitInterrupted
        Just _ -> throwIO e
        Nothing -> case fromException e of
          Just code -> pure (code :: ExitCode)
          Nothing -> do
            let ui = mkUi term False False False True
            putError ui
              (T.pack ("cscli " ++ versionString ++ " hit an error it did not expect: " ++ displayException (e :: SomeException)))
              [T.pack ("This is a bug. Please report it, with the command you ran, at " ++ docsUrl ++ "/issues")]
            pure (ExitFailure 1)
