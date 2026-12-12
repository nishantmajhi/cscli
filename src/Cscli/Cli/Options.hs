-- | The command line: subcommands, flags and help text.
--
-- Global flags are accepted before or after the subcommand
-- (@cscli --json languages@ and @cscli languages --json@ are the same), so
-- that pressing up-arrow and adding a flag at the end always works.
-- Subcommands cannot be abbreviated: a prefix that works today would break
-- when a new command shares it.
module Cscli.Cli.Options
  ( Global (..)
  , Command (..)
  , ViewOptions (..)
  , ServeOptions (..)
  , Invocation (..)
  , parserInfo
  , parserPrefs
  , conciseHelp
  , commandNames
  , docsUrl
  ) where

import Data.Monoid (Any (..), Last (..))
import Options.Applicative
import Options.Applicative.Help.Pretty (Doc)
import qualified Options.Applicative.Help.Pretty as P

import Cscli.Version (versionString)

-- | Flags every command takes. Each is a monoid so that the copy given
-- before the subcommand and the copy given after it combine.
data Global = Global
  { gJson :: Any
  , gPlain :: Any
  , gQuiet :: Any
  , gVerbose :: Any
  , gNoColor :: Any
  , gNoInput :: Any
  , gApiUrl :: Last String
  , gTimeout :: Last Int
  }
  deriving (Eq, Show)

instance Semigroup Global where
  Global a b c d e f g h <> Global a' b' c' d' e' f' g' h' =
    Global (a <> a') (b <> b') (c <> c') (d <> d') (e <> e') (f <> f') (g <> g') (h <> h')

instance Monoid Global where
  mempty = Global mempty mempty mempty mempty mempty mempty mempty mempty

data ViewOptions = ViewOptions
  { viewProgram :: String
  , viewLanguage :: Maybe String
  , viewOutput :: Maybe FilePath
  , viewForce :: Bool
  , viewNoPager :: Bool
  }
  deriving (Eq, Show)

data ServeOptions = ServeOptions
  { servePort :: Maybe Int
  , serveHost :: Maybe String
  , serveRoot :: Maybe FilePath
  }
  deriving (Eq, Show)

data Command
  = Languages
  | Programs String
  | View ViewOptions
  | Serve ServeOptions
  | Help [String]
  deriving (Eq, Show)

data Invocation = Invocation Global Command
  deriving (Eq, Show)

docsUrl :: String
docsUrl = "https://github.com/nishantmajhi/cscli"

parserPrefs :: ParserPrefs
parserPrefs = prefs (showHelpOnEmpty <> columns 80)

parserInfo :: ParserInfo Invocation
parserInfo =
  info
    (versionFlag <*> invocation <**> helper)
    ( fullDesc
        <> headerDoc (Just (P.vsep [P.pretty ("cscli " ++ versionString ++ " - browse and fetch example programs, one directory per language"), P.emptyDoc, topDescription]))
        <> footerDoc (Just topFooter)
    )
  where
    versionFlag = infoOption ("cscli " ++ versionString) (long "version" <> help "Show the version and exit")

invocation :: Parser Invocation
invocation = combine <$> global <*> commands
  where
    combine before (after, cmd) = Invocation (before <> after) cmd

commands :: Parser (Global, Command)
commands =
  hsubparser
    ( commandGroup "Commands:"
        <> metavar "COMMAND"
        <> sub "languages" "List the languages the server has" languagesHelp (pure Languages)
        <> sub "programs" "List the programs in a language" programsHelp (Programs <$> languageArg)
        <> sub "view" "Print the source of a program" viewHelp (View <$> viewOptions)
        <> sub "serve" "Run the API server" serveHelp (Serve <$> serveOptions)
        <> sub "help" "Show help for a command" helpHelp (Help <$> many (strArgument (metavar "COMMAND")))
    )
  where
    sub name desc body p =
      command name $
        info
          ((,) <$> global <*> p)
          (progDesc desc <> footerDoc (Just (P.vsep [body, commandFooter])))
    languageArg = strArgument (metavar "LANGUAGE" <> help "A language, as 'cscli languages' names it")

viewOptions :: Parser ViewOptions
viewOptions =
  ViewOptions
    <$> strArgument (metavar "PROGRAM" <> help "A program's file name, e.g. factorial.php")
    <*> optional
      ( strOption
          ( long "language"
              <> short 'l'
              <> metavar "LANGUAGE"
              <> help "The language to take it from, when more than one has a file of that name"
          )
      )
    <*> optional
      ( strOption
          ( long "output"
              <> short 'o'
              <> metavar "FILE"
              <> help "Write to FILE instead of stdout ('-' means stdout)"
          )
      )
    <*> switch (long "force" <> short 'f' <> help "Overwrite FILE if it exists, without asking")
    <*> switch (long "no-pager" <> help "Do not page the source on a terminal")

serveOptions :: Parser ServeOptions
serveOptions =
  ServeOptions
    <$> optional (option auto (long "port" <> short 'p' <> metavar "PORT" <> help "Port to listen on (default: 6300, or CSCLI_PORT)"))
    <*> optional (strOption (long "host" <> metavar "HOST" <> help "Address to listen on (default: localhost, or CSCLI_HOST)"))
    <*> optional
      ( strOption
          ( long "root"
              <> metavar "DIR"
              <> help "Serve the programs under DIR instead of the built-in ones (or CSCLI_ROOT)"
          )
      )

global :: Parser Global
global =
  Global
    <$> flagAny (long "json" <> help "Print the result as JSON, for scripts")
    <*> flagAny (long "plain" <> help "Print one name per line, with no heading, even on a terminal")
    <*> flagAny (long "quiet" <> short 'q' <> help "Print only the result and errors")
    <*> flagAny (long "verbose" <> help "Also say which URLs are fetched and where a program came from")
    <*> flagAny (long "no-color" <> help "Never use colour (also NO_COLOR, CSCLI_NO_COLOR)")
    <*> flagAny (long "no-input" <> help "Never prompt; fail instead of asking")
    <*> (Last <$> optional (strOption (long "api-url" <> metavar "URL" <> hidden <> help "The API to talk to (default: CSCLI_API_URL, else http://localhost:6300)")))
    <*> (Last <$> optional (option auto (long "timeout" <> metavar "SECONDS" <> hidden <> help "Give up on a request after this long (default: CSCLI_TIMEOUT, else 10)")))
  where
    flagAny m = Any <$> switch (m <> hidden)

-- Help text. Examples come first, as clig.dev suggests: they are what people
-- read.

paragraphs :: [Doc] -> Doc
paragraphs = P.vsep . map (<> P.line) . init'
  where
    init' xs = xs

lines' :: [String] -> Doc
lines' = P.vsep . map P.pretty

examples :: [String] -> Doc
examples xs = lines' ("Examples:" : map ("  " ++) xs)

topDescription :: Doc
topDescription =
  lines'
    [ "cscli asks a cscli API which languages it has, which programs are in a"
    , "language, and what is in a program. 'cscli serve' runs that API."
    ]

topExamples :: Doc
topExamples =
  examples
    [ "cscli languages"
    , "cscli programs php"
    , "cscli view factorial.php"
    , "cscli view factorial.php --language python -o factorial.py"
    , "cscli serve --port 6300"
    ]

topFooter :: Doc
topFooter =
  P.vsep [topExamples, P.emptyDoc, environment]

environment :: Doc
environment =
  lines'
    [ "Environment:"
    , "  CSCLI_API_URL   the API to talk to (default http://localhost:6300)"
    , "  CSCLI_TIMEOUT   seconds before a request gives up (default 10)"
    , "  CSCLI_PAGER     pager for 'view' on a terminal (else PAGER, else less -FIRX)"
    , "  NO_COLOR        set to anything to turn colour off"
    , ""
    , "Exit status: 0 success, 1 failure, 2 bad usage, 3 no such language or"
    , "program, 4 could not reach the API, 130 interrupted."
    , ""
    , "Run 'cscli help COMMAND' or 'cscli COMMAND --help' for more about a command."
    , "Documentation and issues: " ++ docsUrl
    ]

commandFooter :: Doc
commandFooter = lines' ["Documentation and issues: " ++ docsUrl]

languagesHelp :: Doc
languagesHelp =
  paragraphs
    [ examples
        [ "cscli languages"
        , "cscli languages --json | jq -r '.languages[]'"
        ]
    , lines'
        [ "On a terminal the list has a heading. Piped, it is one name per line."
        ]
    ]

programsHelp :: Doc
programsHelp =
  paragraphs
    [ examples
        [ "cscli programs php"
        , "cscli programs 'c#'"
        , "cscli programs python --json"
        ]
    , lines'
        [ "Run 'cscli languages' to see which language names are valid."
        ]
    ]

viewHelp :: Doc
viewHelp =
  paragraphs
    [ examples
        [ "cscli view factorial.php"
        , "cscli view factorial.php > factorial.php"
        , "cscli view factorial.php -o factorial.php"
        , "cscli view factorial.php --language python"
        ]
    , lines'
        [ "The source is printed byte for byte, with nothing added, so redirecting"
        , "it gives an exact copy. On a terminal it goes through a pager."
        , ""
        , "A name on its own is looked for in every language, alphabetically, and"
        , "the first match wins. Use --language when two languages have a file of"
        , "the same name."
        , ""
        , "An existing FILE is not overwritten without asking, or without --force"
        , "when there is no terminal to ask on."
        ]
    ]

serveHelp :: Doc
serveHelp =
  paragraphs
    [ examples
        [ "cscli serve"
        , "cscli serve --port 8080 --host 0.0.0.0"
        , "cscli serve --root ./programs"
        ]
    , lines'
        [ "Serves the HTTP API that the other commands talk to. Without --root"
        , "it serves the programs built into this executable. With --root, every"
        , "directory under DIR is a language and every file in one is a program;"
        , "changes show up without a restart."
        , ""
        , "Endpoints: GET /languages, /list/LANGUAGE, /view/PROGRAM,"
        , "/view/LANGUAGE/PROGRAM, and /api for the reference. Send"
        , "'Accept: application/json' for JSON."
        , ""
        , "Press Ctrl-C to stop."
        ]
    ]

helpHelp :: Doc
helpHelp = examples ["cscli help", "cscli help view"]

-- | The subcommands, for suggestions when one is mistyped.
commandNames :: [String]
commandNames = ["languages", "programs", "view", "serve", "help"]

-- | What a bare @cscli@ prints: what it is, a couple of examples, and where
-- to find the rest.
conciseHelp :: String
conciseHelp =
  unlines
    [ "cscli - browse and fetch example programs, one directory per language"
    , ""
    , "Usage: cscli COMMAND [OPTIONS]"
    , ""
    , "Examples:"
    , "  cscli languages            list the languages"
    , "  cscli programs php         list the programs in one"
    , "  cscli view factorial.php   print one"
    , "  cscli serve                run the API they talk to"
    , ""
    , "Run 'cscli --help' for every command and option."
    ]
