# ☕ ArtisanBrew: Cloud-Native Cafe Management Platform

![Azure](https://img.shields.io/badge/azure-%230072C6.svg?style=for-the-badge&logo=microsoftazure&logoColor=white)
![Java](https://img.shields.io/badge/java-%23ED8B00.svg?style=for-the-badge&logo=openjdk&logoColor=white)
![Spring Boot](https://img.shields.io/badge/spring-%236DB33F.svg?style=for-the-badge&logo=spring&logoColor=white)
![React](https://img.shields.io/badge/react-%2320232a.svg?style=for-the-badge&logo=react&logoColor=%2361DAFB)
![TailwindCSS](https://img.shields.io/badge/tailwindcss-%2338B2AC.svg?style=for-the-badge&logo=tailwind-css&logoColor=white)

**Author:** Sadar Hussain  
**Architecture Model:** Eventual Consistency, Serverless Compute, Edge Caching  

ArtisanBrew is an enterprise-grade, full-stack cafe management system built to handle high-concurrency read traffic. By moving away from a traditional monolithic server, this project utilizes a highly optimized Eventual Consistency model on Microsoft Azure to minimize compute costs while guaranteeing sub-millisecond latency for the end-user.

---

## ✨ Key Features
* **Zero-Latency Menu Browsing:** Menu items and recent orders are served entirely from a serverless Edge Cache (Azure Blob Storage), bypassing the database entirely for standard user traffic.
* **ACID Compliant Transactions:** All financial data and inventory decrements are processed securely via an isolated Azure SQL Database.
* **Serverless CRON Syncing:** A lightweight Azure Container Instance (ACI) wakes up every 30 minutes, queries the relational database, pushes a static JSON snapshot to the edge, and gracefully spins down to save costs.
* **Global Security:** Azure Front Door acts as the global entry point, utilizing a Web Application Firewall (WAF) to prevent malicious traffic from ever reaching the storage account.

---

## 🏗️ System Architecture Topology

```mermaid
graph TD
    %% Define Edge/Public Layer
    subgraph Public_Internet [🌐 Public Internet & Routing]
        User([👤 Client Browser])
        FrontDoor[🛡️ Azure Front Door / CDN & WAF]
    end

    %% Define Main Azure Region
    subgraph Azure_Region [☁️ Azure Region: Southeast Asia]
        %% Publicly Available Cache
        Blob[📦 Azure Blob Storage <br> Frontend Hosting & app-cache]

        %% Secured Private Network
        subgraph VNet [🔒 Isolated Azure Virtual Network]
            ACI[⚙️ Azure Container Instance <br> Background CRON Worker]
            SQL[(🗄️ Primary Azure SQL Database)]
            Replica[(🗄️ SQL Read-Replica <br> Disaster Recovery)]
        end
    end

    %% Data Streams & Traffic Flow
    User -->|1. HTTPS Request| FrontDoor
    FrontDoor -->|2. Edge Cache Route| Blob
    ACI -->|3. Scheduled 30m Sync| SQL
    ACI -->|4. Push JSON Snapshot| Blob
    SQL -.->|5. Active Geo-Replication| Replica

    %% Custom Styling
    style Public_Internet fill:none,stroke:#333,stroke-width:2px,stroke-dasharray: 5 5
    style Azure_Region fill:none,stroke:#007fff,stroke-width:2px
    style VNet fill:none,stroke:#00a651,stroke-width:2px