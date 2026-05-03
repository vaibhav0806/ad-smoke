{-# LANGUAGE DataKinds         #-}
{-# LANGUAGE DeriveGeneric     #-}
{-# LANGUAGE TemplateHaskell   #-}
{-# LANGUAGE TypeOperators     #-}

module Api
  ( API
  , VersionResponse(..)
  , commitSha
  , uptimeSeconds
  ) where

import Control.Lens   (makeLenses)
import Data.Aeson
import Data.Text      (Text)
import GHC.Generics   (Generic)
import Servant

data VersionResponse = VersionResponse
  { _commitSha     :: Text
  , _uptimeSeconds :: Int
  } deriving (Eq, Show, Generic)

makeLenses ''VersionResponse

instance ToJSON VersionResponse where
  toJSON (VersionResponse sha uptime) =
    object
      [ "commit_sha"     .= sha
      , "uptime_seconds" .= uptime
      ]

instance FromJSON VersionResponse where
  parseJSON = withObject "VersionResponse" $ \v ->
    VersionResponse
      <$> v .: "commit_sha"
      <*> v .: "uptime_seconds"

type API = "version" :> Get '[JSON] VersionResponse
