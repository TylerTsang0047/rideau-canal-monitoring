# rideau-canal-monitoring
# Rideau Canal Skateway – Real-time Monitoring System

## Student Information

- **Name:** Tyler Tsang
- **Student ID:** 041297555
- **Course:** CST8916 - Remote Data and Real-time Applications

## 2. Project Overview

This project implements a real-time monitoring system for the Rideau Canal Skateway using Azure cloud services. Three simulated IoT sensors collect environmental readings from Dow's Lake, Fifth Avenue, and the National Arts Centre (NAC).

The system processes incoming sensor data, calculates environmental aggregations, classifies ice safety conditions, and displays the results through a cloud-hosted web dashboard.

## 3. Scenario Overview

The Rideau Canal Skateway requires continuous environmental monitoring to support skating safety. The objective of this project is to demonstrate how cloud-based streaming services can collect, process, store, and visualize sensor data.

The system monitors:

- Ice thickness
- Surface temperature
- Snow accumulation
- External temperature

## 4. System Architecture

![System Architecture](architecture/architecture-diagram.png)

Simulated IoT devices send JSON telemetry to Azure IoT Hub every 10 seconds. Azure Stream Analytics processes incoming readings using five-minute tumbling windows and calculates aggregated environmental measurements.

The processed data is stored in Azure Cosmos DB for dashboard queries and Azure Blob Storage for historical archival. A Node.js Express application hosted on Azure App Service retrieves the data and displays it using Chart.js.

## 5. Implementation Overview

### 5.1 IoT Sensor Simulation

The sensor simulator was developed using Python and the Azure IoT Device SDK. Each simulated device generates randomized environmental readings and sends them to IoT Hub.

### 5.2 Azure IoT Hub

Azure IoT Hub provides centralized device registration and telemetry ingestion for the three simulated sensor locations.

![IoT Hub Devices](screenshots/01-iot-hub-devices.png)

![IoT Hub Metrics](screenshots/02-iot-hub-metrics.png)

### 5.3 Azure Stream Analytics

Stream Analytics processes readings using five-minute tumbling windows grouped by location.

The query calculates average, minimum and maximum ice thickness and surface temperature, maximum snow accumulation, average external temperature, and reading count.

Safety status is calculated using the average ice thickness and average surface temperature.

- Safe: Ice thickness ≥ 30 cm and surface temperature ≤ -2°C.
- Caution: Ice thickness ≥ 25 cm and surface temperature ≤ 0°C, when the Safe condition is not met.
- Unsafe: All other conditions.

[View Stream Analytics Query](stream-analytics/query.sql)

![Stream Analytics Query](screenshots/03-stream-analytics-query.png)

![Stream Analytics Running](screenshots/04-stream-analytics-running.png)

### 5.4 Azure Cosmos DB

Aggregated sensor readings are stored in a NoSQL database.

- Database: RideauCanalDB
- Container: SensorAggregations
- Partition key: /location
- Document ID: Location and aggregation timestamp

![Cosmos DB Data](screenshots/05-cosmos-db-data.png)

### 5.5 Azure Blob Storage

Blob Storage archives processed sensor data in line-separated JSON format.

- Container: historical-data
- Path pattern: aggregations/{date}/{time}

![Blob Storage Files](screenshots/06-blob-storage-files.png)

### 5.6 Web Dashboard

The dashboard uses Node.js, Express, the Azure Cosmos DB SDK, HTML, CSS, JavaScript, and Chart.js.

The dashboard displays the latest readings for each location, safety classifications, overall system status, and historical charts for the previous hour.

The dashboard automatically refreshes every 30 seconds.

![Local Dashboard](screenshots/07-dashboard-local.png)

### 5.7 Azure App Service

The dashboard is deployed to Azure App Service using GitHub Actions. Database credentials are configured through App Service environment variables rather than being stored in the source code.

![Azure Dashboard](screenshots/08-dashboard-azure.png)
![Azure Dashboard](screenshots/09-dashboard-azure.png)

## 6. Repository Links

- Sensor Simulation: [Sensor Simulation URL](https://github.com/TylerTsang0047/rideau-canal-sensor-simulation)
- Web Dashboard: [Web Dashboard URL](https://github.com/TylerTsang0047/rideau-canal-dashboard)
- Live Dashboard: [Live Dashboard URL](rideau-canal-dashboard-tyler-ckh9cbf8d6fkcafy.swedencentral-01.azurewebsites.net)

## 7. Video Demonstration

[Youtube Video Link](https://youtu.be/LYfpRE6di0o)

## 8. Setup Instructions

### Prerequisites

- Azure subscription
- Python
- Node.js
- Git
- Visual Studio Code

### Setup

1. Create the Azure resource group.
2. Provision IoT Hub and register three devices.
3. Configure the Python sensor simulator.
4. Create Cosmos DB and Blob Storage.
5. Configure Stream Analytics inputs, outputs and query.
6. Start Stream Analytics and the simulator.
7. Verify that processed data reaches Cosmos DB and Blob Storage.
8. Configure and run the dashboard locally.
9. Deploy the dashboard to Azure App Service.

Detailed component setup instructions are provided in the sensor simulation and dashboard repositories.

## 9. Results and Analysis

The expected message rate is 18 readings per minute across the three simulated locations. Each complete five-minute window should contain approximately 30 readings per location and produce three aggregated documents.

The dashboard is designed to refresh every 30 seconds, while new aggregated readings are produced every five minutes.

![Iot Message Frequency](screenshots/10-iot-message-frequency.png)
![DB Aggregations](screenshots/11-db-aggregations.png)
![Tumbling Window Frequency](screenshots/12-5min-tumbling-window.png)
![Statuses and Refresh Rate](screenshots/13-statuses-refresh-rate.png)
![Simulation Results](screenshots/14-testing-results.png)


## 10. Challenges and Solutions

A challenge that I had was creating each of the components due to policy errors and certain regions were not available for me when creating the components. To resolve this, I found that france central seemed to have the most components available to me. I then found that the components that were not available on france central were available in sweden central so I made all other components on that region.

## 11. AI Tools Disclosure

- **Tool:** ChatGPT
- **Purpose:** Assistance with architecture planning, code generation, Azure configuration guidance, and documentation.
- **Extent:** ChatGPT provided initial Python simulation code, Stream Analytics SQL, Node.js backend code, frontend code, and documentation templates.

I used ai to create the basic code of each of my components then made modifications to each of them to fit the scenario and each of the test cases. I then did some changes while testing each of the parts of the application to ensure it works in multiple different cases. I then did the testing to verify that the changes I made in the code reflected the changes in the data being sent to the cloud.

## 12. References

- Microsoft Azure IoT Hub documentation: https://learn.microsoft.com/azure/iot-hub/
- Microsoft Azure Stream Analytics documentation: https://learn.microsoft.com/azure/stream-analytics/
- Microsoft Azure Cosmos DB documentation: https://learn.microsoft.com/azure/cosmos-db/
- Microsoft Azure Blob Storage documentation: https://learn.microsoft.com/azure/storage/blobs/
- Microsoft Azure App Service documentation: https://learn.microsoft.com/azure/app-service/
- Chart.js documentation: https://www.chartjs.org/docs/
