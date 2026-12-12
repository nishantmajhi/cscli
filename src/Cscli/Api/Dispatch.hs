{-# LANGUAGE OverloadedStrings #-}

-- | The whole route table, as a function from a request to a 'Response'.
--
-- It reads no socket, sends nothing and prints nothing, so the test suite
-- can cover every route and every error without a server.
module Cscli.Api.Dispatch
  ( Request (..)
  , request
  , dispatch
  , route
  , cacheable
  , etagMatches
  , languageHeader
  ) where

import qualified Crypto.Hash.SHA256 as SHA256
import qualified Data.ByteString as B
import qualified Data.ByteString.Base16 as Base16
import qualified Data.ByteString.Char8 as BC
import Data.CaseInsensitive (CI)

import Cscli.Api.Response
import Cscli.Api.Router
import Cscli.Catalog
import Cscli.Name

data Request = Request
  { reqPath :: B.ByteString
    -- ^ the raw request path
  , reqJson :: Bool
    -- ^ whether the client asked for JSON
  , reqIfNoneMatch :: Maybe B.ByteString
  }
  deriving (Eq, Show)

-- | A plain-text GET of a path, with no validators.
request :: B.ByteString -> Request
request path = Request path False Nothing

-- | The header every successful @/view@ carries, naming the language that
-- answered. With a bare program name it is the only way a caller can tell
-- which of several same-named files it got.
languageHeader :: CI B.ByteString
languageHeader = "X-Cscli-Language"

dispatch :: Catalog -> Request -> IO Response
dispatch catalog req = cacheable (reqIfNoneMatch req) <$> route catalog (reqJson req) (parseRoute (reqPath req))

-- | The routing decision, before any caching headers are worked out.
route :: Catalog -> Bool -> Route -> IO Response
route catalog json r
  | B.null (routeUri r) = pure (response 200 welcomeText)
  | otherwise = case routeSegments r of
      ("api" : _) -> pure (response 200 referenceText)
      ("languages" : _) -> do
        languages <- catalogLanguages catalog
        pure (ok (listBody json "Supported Languages" "languages" languages))
      ("list" : _) -> listRoute catalog json (segment 1 r)
      ("view" : _) -> viewRoute catalog json (segment 1 r) (segment 2 r)
      _ ->
        pure $
          failure json 404
            ("Unknown endpoint: '/" <> routeUri r <> "'.")
            "See /api for the list of available endpoints."
  where
    ok (body, contentType) = Response 200 body contentType []

-- | GET /list/{language}
listRoute :: Catalog -> Bool -> Maybe Name -> IO Response
listRoute _ json Nothing =
  pure $
    failure json 400
      "Missing language name."
      "Usage: /list/{language_name}, e.g. /list/php. See /api for the full reference."
listRoute catalog json (Just language) = do
  found <- catalogPrograms catalog language
  pure $ case found of
    Nothing -> unsupported json language
    Just programs ->
      let (body, contentType) = listBody json ("Programs in " <> nameText language) "programs" programs
       in Response 200 body contentType []

-- | GET /view/{program} and GET /view/{language}/{program}.
--
-- The one-segment form looks in every language, in sorted order, and the
-- first match answers. The two-segment form says which language to use.
viewRoute :: Catalog -> Bool -> Maybe Name -> Maybe Name -> IO Response
viewRoute _ json Nothing _ =
  pure $
    failure json 400
      "Missing program name."
      "Usage: /view/{program_name}, e.g. /view/factorial.php. See /api for the full reference."
viewRoute catalog json (Just program) Nothing = answer json program <$> findProgram catalog program
viewRoute catalog json (Just language) (Just program) = do
  known <- hasLanguage catalog language
  if known
    then answer json program <$> catalogRead catalog language program
    else pure (unsupported json language)

answer :: Bool -> Name -> ReadResult -> Response
answer json program result = case result of
  Found language contents -> Response 200 contents textType [(languageHeader, language)]
  TooLarge size ->
    failure json 413
      ("Program '" <> program <> "' is too large to serve.")
      ("It is " <> BC.pack (show size) <> " bytes and the limit is " <> BC.pack (show maxFileBytes) <> ".")
  Unreadable ->
    failure json 500
      ("Program '" <> program <> "' could not be read.")
      "It is listed but the server could not open it; this is a problem with the server, not the request."
  Missing ->
    failure json 404
      ("Program '" <> program <> "' not found.")
      "See /list/{language_name} to browse available programs."

unsupported :: Bool -> Name -> Response
unsupported json language =
  failure json 404
    ("'" <> language <> "' is currently not supported.")
    "See /languages for the list of supported languages."

failure :: Bool -> Int -> B.ByteString -> B.ByteString -> Response
failure json status message hint =
  let (body, contentType) = errorBody json message hint
   in Response status body contentType []

-- | Add validators to a successful response, and turn it into a 304 when
-- the client already has that exact body.
--
-- The tag is a SHA-256 of the body rather than a modification time, because
-- the list endpoints have no single file behind them and because a checkout
-- changes mtimes without changing bytes. Errors get no tag, so nothing
-- caches a 404.
cacheable :: Maybe B.ByteString -> Response -> Response
cacheable ifNoneMatch r
  | resStatus r /= 200 = r
  | maybe False (`etagMatches` etag) ifNoneMatch = (withHeaders validators r) {resStatus = 304, resBody = ""}
  | otherwise = withHeaders validators r
  where
    etag = "\"" <> Base16.encode (SHA256.hash (resBody r)) <> "\""
    validators = [("ETag", etag), ("Cache-Control", "public, max-age=300")]

-- | Whether an If-None-Match header covers a tag. The header is a
-- comma-separated list or @*@, and an entry may carry a @W/@ prefix; RFC 9110
-- specifies weak comparison here, so @W/"x"@ and @"x"@ match.
etagMatches :: B.ByteString -> B.ByteString -> Bool
etagMatches header etag
  | trim header == "*" = True
  | otherwise = any ((== weak etag) . weak) (BC.split ',' header)
  where
    weak tag = let t = trim tag in maybe t id (B.stripPrefix "W/" t)
    trim = BC.dropWhileEnd isSpace . BC.dropWhile isSpace
    isSpace c = c == ' ' || c == '\t'
