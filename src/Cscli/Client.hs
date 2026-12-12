{-# LANGUAGE OverloadedStrings #-}

-- | The HTTP calls the command-line half makes.
--
-- This is the only part of the client that knows there is HTTP. Commands get
-- names and bytes back, or an 'ApiError' that says what went wrong in terms a
-- command can turn into a sentence.
module Cscli.Client
  ( ClientConfig (..)
  , Client
  , clientBaseUrl
  , newClient
  , ApiError (..)
  , Viewed (..)
  , fetchLanguages
  , fetchPrograms
  , fetchProgram
  , encodeSegment
  , requestUrl
  ) where

import Control.Exception (try)
import Data.Aeson ((.:), (.:?))
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.Key as Key
import qualified Data.Aeson.Types as Aeson
import qualified Data.ByteString as B
import qualified Data.ByteString.Char8 as BC
import qualified Data.ByteString.Lazy as BL
import Data.Char (toUpper)
import Data.List (dropWhileEnd, isPrefixOf)
import Data.Text (Text)
import qualified Data.Text as T
import qualified Network.HTTP.Client as HC
import Network.HTTP.Client.TLS (newTlsManager)
import qualified Network.HTTP.Types as H
import Numeric (showHex)
import System.Timeout (timeout)

import Cscli.Name
import Cscli.Version (versionString)

data ClientConfig = ClientConfig
  { configBaseUrl :: String
  , configTimeout :: Int
    -- ^ seconds for a whole request, connecting included
  }
  deriving (Eq, Show)

data Client = Client
  { clientConfig :: ClientConfig
  , clientManager :: HC.Manager
  }

clientBaseUrl :: Client -> String
clientBaseUrl = configBaseUrl . clientConfig

-- | What can go wrong, in the terms a command needs.
data ApiError
  = InvalidUrl String
    -- ^ the API URL itself is not usable
  | Unreachable String String
    -- ^ the URL tried, and why it could not be reached
  | TimedOut String Int
    -- ^ the URL tried, and the timeout in seconds
  | NotFound Text (Maybe Text)
    -- ^ the server's message and hint for a 404
  | ServerError Int Text (Maybe Text)
    -- ^ any other failure status, with the server's message and hint
  | BadResponse String
    -- ^ the server answered with something that is not the API
  deriving (Eq, Show)

-- | One program, with the language the server says it came from, when it
-- says.
data Viewed = Viewed
  { viewedSource :: B.ByteString
  , viewedLanguage :: Maybe Name
  }
  deriving (Eq, Show)

-- | A client for an API at a base URL. A URL with a path works:
-- @http://host/cscli@ asks for @http://host/cscli/languages@.
newClient :: ClientConfig -> IO (Either ApiError Client)
newClient config
  | not ("http://" `isPrefixOf` lower url || "https://" `isPrefixOf` lower url) =
      pure (Left (InvalidUrl url))
  | otherwise = case HC.parseRequest url of
      Nothing -> pure (Left (InvalidUrl url))
      Just _ -> Right . Client config <$> newTlsManager
  where
    url = configBaseUrl config
    lower = map toLowerAscii

toLowerAscii :: Char -> Char
toLowerAscii c
  | c >= 'A' && c <= 'Z' = toEnum (fromEnum c + 32)
  | otherwise = c

fetchLanguages :: Client -> IO (Either ApiError [Name])
fetchLanguages client = (>>= parseList "languages") <$> get client ["languages"]

fetchPrograms :: Client -> Name -> IO (Either ApiError [Name])
fetchPrograms client language = (>>= parseList "programs") <$> get client ["list", language]

-- | A program by name, from a named language or, without one, from the first
-- language that has it.
fetchProgram :: Client -> Maybe Name -> Name -> IO (Either ApiError Viewed)
fetchProgram client language program = fmap toViewed <$> get client (["view"] ++ maybe [] pure language ++ [program])
  where
    toViewed r = Viewed (BL.toStrict (HC.responseBody r)) (lookup "X-Cscli-Language" (HC.responseHeaders r))

-- | One name as one percent-encoded path segment.
--
-- Everything but the unreserved characters is encoded, so @c#@ and @c++@
-- arrive intact. A name that is only dots is encoded too: @.@ and @..@ are
-- path steps, and @list/..@ would otherwise resolve to the API's root and
-- list its welcome text as programs.
encodeSegment :: Name -> B.ByteString
encodeSegment name
  | not (B.null name) && B.all (== 0x2E) name = B.concat (replicate (B.length name) "%2E")
  | otherwise = B.concatMap enc name
  where
    enc w
      | unreserved w = B.singleton w
      | otherwise = BC.pack ('%' : map toUpper (pad (showHex w "")))
    pad s = if length s < 2 then '0' : s else s
    unreserved w =
      (w >= 0x41 && w <= 0x5A) || (w >= 0x61 && w <= 0x7A) || (w >= 0x30 && w <= 0x39)
        || w `elem` [0x2D, 0x2E, 0x5F, 0x7E]

-- | The full URL for a list of path segments.
requestUrl :: String -> [Name] -> String
requestUrl base segments =
  dropWhileEnd (== '/') base ++ "/" ++ BC.unpack (B.intercalate "/" (map encodeSegment segments))

get :: Client -> [Name] -> IO (Either ApiError (HC.Response BL.ByteString))
get client segments = case HC.parseRequest url of
  Nothing -> pure (Left (InvalidUrl (configBaseUrl config)))
  Just req0 -> do
    let req =
          req0
            { HC.requestHeaders =
                [ (H.hAccept, "application/json")
                , (H.hUserAgent, BC.pack ("cscli/" ++ versionString))
                ]
            , HC.responseTimeout = HC.responseTimeoutMicro micros
            , HC.redirectCount = 3
            }
    -- The outer timeout also covers name resolution and connecting, which
    -- the response timeout does not.
    result <- timeout micros (try (HC.httpLbs req (clientManager client)))
    pure $ case result of
      Nothing -> Left (TimedOut url seconds)
      Just (Left e) -> Left (fromException e)
      Just (Right r) -> checkStatus r
  where
    config = clientConfig client
    url = requestUrl (configBaseUrl config) segments
    seconds = configTimeout config
    micros = seconds * 1000000

    fromException :: HC.HttpException -> ApiError
    fromException (HC.InvalidUrlException _ _) = InvalidUrl (configBaseUrl config)
    fromException (HC.HttpExceptionRequest _ content) = case content of
      HC.ResponseTimeout -> TimedOut url seconds
      HC.ConnectionTimeout -> TimedOut url seconds
      HC.ConnectionFailure e -> Unreachable url (show e)
      HC.TooManyRedirects _ -> BadResponse "it redirected too many times"
      other -> Unreachable url (show other)

checkStatus :: HC.Response BL.ByteString -> Either ApiError (HC.Response BL.ByteString)
checkStatus r
  | code == 404 = Left (uncurry NotFound (errorParts r))
  | code >= 400 = Left (uncurry (ServerError code) (errorParts r))
  | code /= 200 = Left (BadResponse ("it answered with HTTP " ++ show code))
  | otherwise = Right r
  where
    code = H.statusCode (HC.responseStatus r)

-- | The message and hint of an error response, from its JSON or, from a
-- server that sent text, its first two lines.
errorParts :: HC.Response BL.ByteString -> (Text, Maybe Text)
errorParts r = case Aeson.decode (HC.responseBody r) >>= Aeson.parseMaybe parser of
  Just parts -> parts
  Nothing -> case filter (not . T.null) (T.lines (nameText (BL.toStrict (HC.responseBody r)))) of
    [] -> (T.pack ("HTTP " ++ show (H.statusCode (HC.responseStatus r))), Nothing)
    [message] -> (message, Nothing)
    (message : hint : _) -> (message, Just hint)
  where
    parser = Aeson.withObject "error" $ \o -> (,) <$> o .: "error" <*> o .:? "hint"

-- | A list response: @{"key": [...]}@ as JSON, or a @- name@ per line from a
-- server that answered in text.
parseList :: Text -> HC.Response BL.ByteString -> Either ApiError [Name]
parseList key r
  | isJson = case Aeson.decode body >>= Aeson.parseMaybe (Aeson.withObject "list" (.: Key.fromText key)) of
      Just items -> Right (map fromText items)
      Nothing -> Left (BadResponse ("its JSON has no \"" ++ T.unpack key ++ "\" list"))
  | otherwise = Right [B.drop 2 line | line <- BC.lines (BL.toStrict body), "- " `B.isPrefixOf` line]
  where
    body = HC.responseBody r
    isJson = maybe False ("application/json" `B.isPrefixOf`) (lookup H.hContentType (HC.responseHeaders r))
