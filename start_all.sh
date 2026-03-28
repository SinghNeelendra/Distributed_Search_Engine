#!/bin/bash

echo "Starting deployment..."
mkdir -p logs

declare -a components=("SearchEngine" "TransferToBDB" "DistributedSearchEngine-master" "WebCrawler")

for comp in "${components[@]}"; do
    echo "Compiling $comp..."
    (cd "$comp" && mvn clean compile) > "logs/compile_$comp.log" 2>&1
    if [ $? -ne 0 ]; then
        echo "Error: Compilation failed for $comp. Check logs/compile_$comp.log"
        exit 1
    fi
done

echo "Starting Front End Server on port 8080..."
cd SearchEngine
nohup mvn exec:java -Dexec.mainClass="edu.upenn.cis455.JettyServer.MinimalJettyServer" > ../logs/frontend.log 2>&1 &
echo $! > ../logs/frontend.pid
cd ..

echo "Starting TransferToBDB Server on port 8081..."
cd TransferToBDB
nohup mvn exec:java -Dexec.mainClass="edu.upenn.cis455.JettyServer.MinimalJettyServer" -Dexec.args="http://localhost:8080 8081" > ../logs/transfer.log 2>&1 &
echo $! > ../logs/transfer.pid
cd ..

echo "Starting IndexServer..."
cd DistributedSearchEngine-master
nohup mvn exec:java -Dexec.mainClass="com.cis455.indexserver.jetty.JettyServer" -Dexec.args="http://localhost:8080" > ../logs/indexserver.log 2>&1 &
echo $! > ../logs/indexserver.pid
cd ..

echo "Starting WebCrawler Monitoring Server on port 8083 (no sudo)..."
cd WebCrawler
nohup mvn exec:java -Dexec.mainClass="edu.upenn.cis455.JettyServer.MinimalJettyServer" -Dexec.args="8083" > ../logs/crawler_monitor.log 2>&1 &
echo $! > ../logs/crawler_monitor.pid
cd ..

echo "Starting WebCrawler Worker..."
cd WebCrawler
nohup mvn exec:java -Dexec.mainClass="edu.upenn.cis455.worker.Worker" -Dexec.args="localhost:8083 8082" > ../logs/crawler_worker.log 2>&1 &
echo $! > ../logs/crawler_worker.pid
cd ..

echo ""
echo "All services started! Check the logs/ folder for output."
echo "You can view the search engine at http://localhost:8080"
echo "To stop all services, run ./stop_all.sh"
