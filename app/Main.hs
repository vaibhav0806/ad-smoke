module Main where

import Network.Wai.Handler.Warp (run)
import Server                   (app, mkServerState)

main :: IO ()
main = do
  st <- mkServerState
  putStrLn "Server listening on port 8080"
  run 8080 (app st)
