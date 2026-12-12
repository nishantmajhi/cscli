-- | Names of languages and programs.
--
-- A name is a file or directory name, and on most systems that is a sequence
-- of bytes rather than text. The server reads names from a directory listing
-- and receives them in URLs, and both are bytes, so a name is kept as bytes
-- until the moment it has to become text (JSON, or a message on a terminal),
-- where a byte that is not UTF-8 becomes U+FFFD.
module Cscli.Name
  ( Name
  , nameText
  , nameString
  , fromText
  , fromString
  , encodeFs
  , decodeFs
  ) where

import qualified Data.ByteString as B
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.Encoding as TE
import qualified Data.Text.Encoding.Error as TE
import qualified GHC.Foreign as GHC
import GHC.IO.Encoding (getFileSystemEncoding)

-- | A language or program name, as raw bytes.
type Name = B.ByteString

-- | A name as text. Invalid UTF-8 becomes U+FFFD.
nameText :: Name -> Text
nameText = TE.decodeUtf8With TE.lenientDecode

-- | A name as a 'String' for display.
nameString :: Name -> String
nameString = T.unpack . nameText

fromText :: Text -> Name
fromText = TE.encodeUtf8

fromString :: String -> Name
fromString = fromText . T.pack

-- | A path component from the filesystem, as the bytes it is on disk.
--
-- 'System.Directory.listDirectory' decodes names with the filesystem
-- encoding, which round-trips bytes that are not valid in it; encoding with
-- the same encoding gives the original bytes back.
encodeFs :: FilePath -> IO Name
encodeFs path = do
  enc <- getFileSystemEncoding
  GHC.withCStringLen enc path B.packCStringLen

-- | The inverse of 'encodeFs'.
decodeFs :: Name -> IO FilePath
decodeFs name = do
  enc <- getFileSystemEncoding
  B.useAsCStringLen name (GHC.peekCStringLen enc)
