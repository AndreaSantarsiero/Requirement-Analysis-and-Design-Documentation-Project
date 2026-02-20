# Best Bike Paths - RASD & DD project

**Best Bike Paths (BBP)** is an ecosystem designed for the modern cyclist. Developed as part of the **Software Engineering 2** course at Politecnico di Milano, this project focuses on the formal specification and architectural design of a platform that crowdsources road quality.  
By leveraging mobile sensors (accelerometers & gyroscopes) and user reports, BBP creates a real-time inventory of bike paths, filtering out the potholes and highlighting the "optimal" routes.  
If you wish to know more about this project, please refer to the [project assignment](Assignment_RDD_2025-2026.pdf).

---

## Overview

BBP allows both **registered** and **anonymous** users to explore, record, and contribute information about bike routes.  
The system combines **user-generated data** with **sensor-based detections** and **external weather information** to deliver reliable and dynamic insights about biking conditions.  
The project focuses on two main documents:
- **RASD** – *Requirements Analysis and Specification Document*  
- **DD** – *Design Document*

---

## Domain Analysis

To map the world of cycling, we first had to define its logic. The following **Domain Level Class Diagram** illustrates the core entities such as Users, Trips, and BikePaths, and how they interact to handle both reports and automated sensor data.

![Domain Level Class Diagram](Images/DomainLevelClassDiagram.png)

---

## User Interface

The interface was designed to be "commuter-friendly." Whether a user is manually reporting a broken bike lane or letting the app's **Automated Mode** detect bumps in the road via GPS and IMU sensors, the flow remains intuitive and distraction-free.

![User Interface](Images/UserInterface.png)

---

## System Architecture

Moving from requirements to design, the **Component Diagram** breaks down the BBP architecture. It showcases the modularity between the Mobile App, the Reporting Engine and the Search Engine, which resolves conflicting reports and provides final aggregated scores related to bike paths.

![Component Diagram](Images/ComponentDiagram.png)

---

## Infrastructure & Deployment

Finally, the **Deployment Diagram** outlines the physical distribution of the system, highlighting the client-server relationship between the Android/iOS devices and the cloud-hosted backend services and databases.

![Deployment Diagram](Images/DeploymentDiagram.png)

---

## Authors

- [Andrea Santarsiero](https://github.com/AndreaSantarsiero)  
- [Giovanni Stanghellini](https://github.com/gio-stanga)  
- [Leonardo Tisato](https://github.com/leonardotisato)
