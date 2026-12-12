{-# LANGUAGE OverloadedStrings #-}

-- | The route table as a WAI application, and @cscli serve@'s HTTP server.
--
-- This is the only module that knows about WAI. It reads the request into a
-- 'Request', asks "Cscli.Api.Dispatch", and sends what comes back.
module Cscli.Api.Server
  ( application
  , ServerConfig (..)
  , runServer
  ) where

import Control.Exception (bracket, onException)
import qualified Data.ByteString as B
import qualified Data.ByteString.Char8 as BC
import qualified Data.ByteString.Lazy as BL
import Data.String (fromString)
import qualified Data.Streaming.Network as Net
import qualified Network.HTTP.Types as H
import qualified Network.Socket as N
import qualified Network.Wai as Wai
import qualified Network.Wai.Handler.Warp as Warp
import System.Info (os)

import Cscli.Api.Dispatch
import Cscli.Api.Response
import Cscli.Catalog

-- | The API, given somewhere to report each request (method, path, status).
application :: (B.ByteString -> B.ByteString -> Int -> IO ()) -> Catalog -> Wai.Application
application logRequest catalog req respond
  | Wai.requestMethod req `notElem` [H.methodGet, H.methodHead] = do
      logRequest (Wai.requestMethod req) (Wai.rawPathInfo req) 405
      respond $
        Wai.responseLBS
          H.status405
          [(H.hContentType, textType), ("Allow", "GET, HEAD")]
          "Method not allowed. The API only answers GET and HEAD.\n"
  | otherwise = do
      r <-
        dispatch catalog $
          Request
            { reqPath = Wai.rawPathInfo req
            , reqJson = wantsJson (lookup H.hAccept (Wai.requestHeaders req))
            , reqIfNoneMatch = lookup H.hIfNoneMatch (Wai.requestHeaders req)
            }
      logRequest (Wai.requestMethod req) (Wai.rawPathInfo req) (resStatus r)
      respond $
        Wai.responseLBS
          (H.mkStatus (resStatus r) (statusText (resStatus r)))
          ( (H.hContentType, resContentType r)
              : [(H.hContentLength, BC.pack (show (B.length (resBody r)))) | resStatus r /= 304]
              ++ resHeaders r
          )
          -- 304 is defined as having no body; every other status here has one.
          (if resStatus r == 304 then BL.empty else BL.fromStrict (resBody r))

statusText :: Int -> B.ByteString
statusText code = case code of
  200 -> "OK"
  304 -> "Not Modified"
  400 -> "Bad Request"
  404 -> "Not Found"
  405 -> "Method Not Allowed"
  413 -> "Content Too Large"
  500 -> "Internal Server Error"
  _ -> ""

data ServerConfig = ServerConfig
  { serverHost :: String
  , serverPort :: Int
  , serverReady :: IO ()
    -- ^ run once the socket is listening
  , serverLog :: B.ByteString -> B.ByteString -> Int -> IO ()
  }

-- | Serve until the process is stopped.
--
-- The socket is bound here rather than by Warp so that a port in use is an
-- error on every platform (see 'listenOptions').
runServer :: ServerConfig -> Catalog -> IO ()
runServer config catalog =
  N.withSocketsDo $
    bracket listen N.close $ \sock -> do
      N.withFdSocket sock N.setCloseOnExecIfNeeded
      Warp.runSettingsSocket settings sock (application (serverLog config) catalog)
  where
    -- What Warp's bindPortTCP does, with our options.
    listen = do
      sock <-
        Net.bindPortGenEx
          listenOptions
          N.Stream
          (serverPort config)
          (fromString (serverHost config))
      N.listen sock (max 2048 N.maxListenQueue) `onException` N.close sock
      pure sock
    settings =
      Warp.setHost (fromString (serverHost config))
        . Warp.setPort (serverPort config)
        . Warp.setBeforeMainLoop (serverReady config)
        . Warp.setServerName "cscli"
        $ Warp.defaultSettings

-- | Warp's own options set @SO_REUSEADDR@. On Windows that lets a second
-- process bind a port another one is already listening on, so a second
-- @cscli serve@ would start without error and the two would share
-- connections. Windows gets @SO_EXCLUSIVEADDRUSE@ instead (level
-- @SOL_SOCKET@ = 0xffff, option @~SO_REUSEADDR@ = -5).
listenOptions :: [(N.SocketOption, Int)]
listenOptions
  | os == "mingw32" = [(N.NoDelay, 1), (N.SockOpt 0xffff (-5), 1)]
  | otherwise = [(N.NoDelay, 1), (N.ReuseAddr, 1)] -- what Warp sets
