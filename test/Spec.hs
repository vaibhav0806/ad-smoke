{-# LANGUAGE OverloadedStrings #-}

module Main where

import Api
import Control.Lens             ((^.))
import Data.Aeson               (decode)
import Data.Time.Clock          (addUTCTime, getCurrentTime)
import Network.HTTP.Client      (defaultManagerSettings, httpLbs, newManager, parseRequest, responseBody, responseStatus)
import Network.HTTP.Types.Status (statusCode)
import Network.Wai.Handler.Warp (testWithApplication)
import Server                   (ServerState(..), app)
import Test.Hspec

main :: IO ()
main = hspec spec

spec :: Spec
spec = describe "/version endpoint" $ do
  it "returns commit_sha and uptime_seconds as JSON" $ do
    now <- getCurrentTime
    let past = addUTCTime (-5) now
        st   = ServerState past "abc123def"
    testWithApplication (pure (app st)) $ \port -> do
      mgr  <- newManager defaultManagerSettings
      req  <- parseRequest ("http://127.0.0.1:" ++ show port ++ "/version")
      resp <- httpLbs req mgr
      statusCode (responseStatus resp) `shouldBe` 200
      case decode (responseBody resp) :: Maybe VersionResponse of
        Nothing -> expectationFailure "Could not parse VersionResponse JSON"
        Just ver -> do
          ver ^. commitSha     `shouldBe` "abc123def"
          ver ^. uptimeSeconds `shouldSatisfy` (>= 4)
