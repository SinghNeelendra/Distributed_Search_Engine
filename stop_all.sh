#!/bin/bash

echo "Stopping Java processes..."
pkill -f "edu.upenn.cis455.JettyServer.MinimalJettyServer"
pkill -f "com.cis455.indexserver.jetty.JettyServer"
pkill -f "edu.upenn.cis455.worker.Worker"

echo "All services stopped."
