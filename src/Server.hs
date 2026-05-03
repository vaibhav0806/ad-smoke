{-# LANGUAGE FlexibleInstances     #-}
{-# LANGUAGE MultiParamTypeClasses #-}
{-# LANGUAGE TemplateHaskell       #-}
{-# LANGUAGE TypeOperators         #-}

module Server
  ( ServerState(..)
  , HasServerState(..)
  , serverState
  , startTime
  , gitCommit
  , mkServerState
  , versionHandler
  , server
  , app
  ) where

import Api (API, VersionResponse(..))
import Control.Exception       (IOException, catch, throwIO)
import Control.Lens            (Lens', makeLenses, view, (^.))
import Control.Monad.IO.Class  (MonadIO, liftIO)
import Control.Monad.Reader    (MonadReader, runReaderT)
import Data.Proxy              (Proxy (..))
import Data.Text               (Text, pack)
import Data.Time.Clock         (UTCTime, diffUTCTime, getCurrentTime)
import GHC.Generics            (Generic)
import Servant
import Servant.Server
import System.IO.Error         (isDoesNotExistError)

data ServerState = ServerState
  { _startTime :: UTCTime
  , _gitCommit :: Text
  } deriving (Eq, Show, Generic)

makeLenses ''ServerState

class HasServerState s where
  serverState :: Lens' s ServerState

instance HasServerState ServerState where
  serverState = id

uptimeInSeconds :: UTCTime -> UTCTime -> Int
uptimeInSeconds start now = round (diffUTCTime now start)

readSafe :: FilePath -> IO (Maybe String)
readSafe path =
  (Just <$> readFile path) `catch` \(e :: IOException) ->
    if isDoesNotExistError e then return Nothing else throwIO e

readCommitSha :: IO Text
readCommitSha = do
  let headFile = ".git/HEAD"
  readSafe headFile >>= \case
    Nothing      -> return "unknown"
    Just content -> case words content of
      ("ref:" : refPath : _) ->
        readSafe (".git/" ++ refPath) >>= \case
          Nothing  -> return "unknown"
          Just sha -> return (pack (takeWhile (/= '\n') sha))
      (sha : _) -> return (pack (takeWhile (/= '\n') sha))
      []        -> return "unknown"

mkServerState :: IO ServerState
mkServerState = ServerState <$> getCurrentTime <*> readCommitSha

versionHandler :: (MonadIO m, MonadReader r m, HasServerState r) => m VersionResponse
versionHandler = do
  now <- liftIO getCurrentTime
  st  <- view serverState
  let uptime = uptimeInSeconds (st ^. startTime) now
  pure $ VersionResponse (st ^. gitCommit) uptime

server :: (MonadIO m, MonadReader r m, HasServerState r) => ServerT API m
server = versionHandler

app :: ServerState -> Application
app st = serve api (hoistServer api nat server)
  where
    api :: Proxy API
    api = Proxy

    nat :: ReaderT ServerState Handler a -> Handler a
    nat m = runReaderT m st
