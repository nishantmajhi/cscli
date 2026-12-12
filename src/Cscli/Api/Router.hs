-- | A request path, split into route segments.
--
-- Segments are percent-decoded /after/ the path is split on @/@, so a @%2F@
-- inside a segment cannot invent a new route: it produces a segment with a
-- slash in it, which matches no language and no program. Decoding is what
-- makes @c%23@ and @c%2B%2B@ reach the @c#@ and @c++@ languages, and it is
-- safe because nothing downstream turns a segment into a path without first
-- finding it in a directory listing (see "Cscli.Catalog").
--
-- @+@ is not a space here. That is a rule for query strings only, and @c++@
-- is a real language.
module Cscli.Api.Router
  ( Route (..)
  , parseRoute
  , segment
  ) where

import qualified Data.ByteString as B
import qualified Data.ByteString.Char8 as BC
import Network.HTTP.Types.URI (urlDecode)

import Cscli.Name (Name)

data Route = Route
  { routeUri :: B.ByteString
    -- ^ the path without its outer slashes, still percent-encoded. This is
    -- what an "unknown endpoint" message echoes, encoded on purpose: showing
    -- someone the decoded form of what they sent invites them to send the
    -- decoded form, which is a different request.
  , routeSegments :: [Name]
    -- ^ the decoded segments
  }
  deriving (Eq, Show)

-- | Parse a request path. A query string, if one is still attached, is
-- ignored.
parseRoute :: B.ByteString -> Route
parseRoute raw = Route uri segments
  where
    path = BC.takeWhile (\c -> c /= '?' && c /= '#') raw
    uri = BC.dropWhileEnd (== '/') (BC.dropWhile (== '/') path)
    segments = map (urlDecode False) (BC.split '/' uri)

-- | One decoded segment, or 'Nothing' if the request had no such segment or
-- it was empty. Empty counts as absent, so @/list/@ behaves like @/list@; a
-- segment named @0@ is a segment like any other.
segment :: Int -> Route -> Maybe Name
segment i route = case drop i (routeSegments route) of
  (s : _) | not (B.null s) -> Just s
  _ -> Nothing
