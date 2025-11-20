# Base image: ubuntu:22.04
FROM ubuntu:22.04

# ARGs
ARG TARGETPLATFORM=linux/amd64,linux/arm64
ARG DEBIAN_FRONTEND=noninteractive

# Install OpenJDK 17, Neo4j, and other dependencies
RUN apt-get update && \
    apt-get install -y wget gnupg software-properties-common openjdk-17-jdk curl && \
    wget -O - https://debian.neo4j.com/neotechnology.gpg.key | apt-key add - && \
    echo 'deb https://debian.neo4j.com stable latest' > /etc/apt/sources.list.d/neo4j.list && \
    add-apt-repository universe && \
    apt-get update && \
    apt-get install -y nano unzip neo4j=1:5.5.0 python3-pip git && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Install necessary Python packages
RUN pip3 install --upgrade pip && \
    pip3 install neo4j pandas pyarrow

# Clone gihub repository into cse511 directory
RUN git clone https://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@github.com/Fall-24-CSE511-Data-Processing-at-Scale/Project-1-gbaddela.git /cse511

# Download taxicab dataset into Neo4j import directory
RUN wget -O /cse511/yellow_tripdata_2022-03.parquet https://d37ci6vzurychx.cloudfront.net/trip-data/yellow_tripdata_2022-03.parquet

# Install Neo4j GDS plugin
RUN wget -O /var/lib/neo4j/plugins/neo4j-graph-data-science-2.3.1.jar https://github.com/neo4j/graph-data-science/releases/download/2.3.1/neo4j-graph-data-science-2.3.1.jar

# Expose Neo4j ports
EXPOSE 7474 7687

CMD neo4j start && \
    echo "Waiting for Neo4j to start..." && \
    until curl -s http://localhost:7474 > /dev/null; do \
        sleep 5; \
    done && \
    echo "Running data loader script..." && \
    python3 /cse511/data_loader.py && \
    tail -f /dev/null  # Keep container running