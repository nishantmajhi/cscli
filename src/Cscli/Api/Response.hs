{-# LANGUAGE OverloadedStrings #-}

-- | Responses as values, and the bodies that go in them.
--
-- Nothing here touches the network or the filesystem. A response is decided
-- first and sent afterwards, in one place ("Cscli.Api.Server"), which is
-- what lets the route table be tested without a socket.
module Cscli.Api.Response
  ( Response (..)
  , textType
  , jsonType
  , response
  , withHeaders
  , wantsJson
  , listBody
  , errorBody
  , welcomeText
  , referenceText
  ) where

import Data.Aeson ((.=))
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.Key as Key
import qualified Data.ByteString as B
import qualified Data.ByteString.Char8 as BC
import qualified Data.ByteString.Lazy as BL
import Data.CaseInsensitive (CI)
import qualified Data.CaseInsensitive as CI
import Data.Text (Text)
import qualified Data.Text.Encoding as TE

import Cscli.Name

data Response = Response
  { resStatus :: Int
  , resBody :: B.ByteString
  , resContentType :: B.ByteString
  , resHeaders :: [(CI B.ByteString, B.ByteString)]
    -- ^ everything but Content-Type
  }
  deriving (Eq, Show)

textType, jsonType :: B.ByteString
textType = "text/plain; charset=utf-8"
jsonType = "application/json"

response :: Int -> B.ByteString -> Response
response status body = Response status body textType []

-- | The same response with more headers. A header it already has is kept.
withHeaders :: [(CI B.ByteString, B.ByteString)] -> Response -> Response
withHeaders extra r =
  r {resHeaders = resHeaders r ++ [h | h@(k, _) <- extra, k `notElem` map fst (resHeaders r)]}

-- | Whether an Accept header asks for JSON. Plain text is the default, so a
-- browser address bar and a bare @curl@ both get something readable.
wantsJson :: Maybe B.ByteString -> Bool
wantsJson = maybe False (B.isInfixOf "application/json" . CI.foldCase)

-- | A list of names: @Heading:\\n- one\\n- two\\n@ as text, or
-- @{"key":[...]}@ as JSON.
listBody :: Bool -> Text -> Text -> [Name] -> (B.ByteString, B.ByteString)
listBody True _ key items =
  (json (Aeson.object [Key.fromText key .= map nameText items]), jsonType)
listBody False label _ items = (text, textType)
  where
    heading = TE.encodeUtf8 label
    text
      | null items = heading <> ": (none found)\n"
      | otherwise = heading <> ":\n" <> B.concat ["- " <> item <> "\n" | item <- items]

-- | An error: the message and a line saying what to try instead, as text, or
-- @{"error":...,"hint":...}@ as JSON.
errorBody :: Bool -> B.ByteString -> B.ByteString -> (B.ByteString, B.ByteString)
errorBody True message hint =
  (json (Aeson.object ["error" .= nameText message, "hint" .= nameText hint]), jsonType)
errorBody False message hint = (message <> "\n" <> hint <> "\n", textType)

json :: Aeson.Value -> B.ByteString
json value = BL.toStrict (Aeson.encode value) <> "\n"

welcomeText :: B.ByteString
welcomeText = "Welcome to the backend of CSCLI!\n- use '/api' endpoint to list all the options\n"

-- | The endpoint reference, for a person looking at the API directly.
referenceText :: B.ByteString
referenceText =
  BC.unlines
    [ "============================="
    , "      CSCLI API Reference     "
    , "============================="
    , "A source code retrieval API for CLI tools."
    , ""
    , "list the supported languages"
    , "  GET /languages"
    , ""
    , "list the available programs"
    , "  GET /list/{language_name}"
    , ""
    , "view source code of a program"
    , "  GET /view/{program_name}"
    , "  GET /view/{language_name}/{program_name}"
    , ""
    , "============================="
    , "          Examples            "
    , "============================="
    , "for listing all php programs"
    , "  GET /list/php"
    , ""
    , "for viewing factorial.php"
    , "  GET /view/factorial.php"
    , "  GET /view/php/factorial.php"
    , ""
    , "A program name on its own is searched for in every language, in"
    , "alphabetical order, and the first match wins. Name the language"
    , "too when two languages have a file with the same name. Either way"
    , "the answer carries an X-Cscli-Language header saying which one it"
    , "came from."
    , ""
    , "JSON responses are available on any endpoint by sending"
    , "  Accept: application/json"
    ]
