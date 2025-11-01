# 🚴‍♂️ Best Bike Paths - Software Engineering 2 project

**Best Bike Paths (BBP)** is a software system designed for cyclists and biking enthusiasts.  
It helps users **record, analyze, and share** their biking activities while collaboratively maintaining an up-to-date inventory of the best bike paths available.

---

## 🧭 Overview

BBP allows both **registered** and **anonymous** users to explore, record, and contribute information about bike routes.  
The system combines **user-generated data** with **sensor-based detections** and **external weather information** to deliver reliable and dynamic insights about biking conditions.

---

## 🚀 Main Features

### For Registered Users
- **Trip Recording**
  - Record trips manually or automatically.
  - Automatic mode collects GPS and IMU (accelerometer, gyroscope) data.
  - Detects potential obstacles (e.g., potholes) and requests user confirmation.
- **Statistics and Insights**
  - View total distance, average speed, and other performance metrics.
  - Enriched automatically with real-time weather information.
- **Path Contributions**
  - Add or update the condition of bike paths (e.g., optimal, medium, requires maintenance).
  - Report and confirm obstacles for community visibility.
  - Decide which data to **publish** or keep private.

### For All Users (Registered or Anonymous)
- **Path Browsing**
  - Search bike paths between any origin and destination.
  - View them directly on an interactive map.
  - Compare multiple paths ranked by a calculated **score**.
- **Path Scoring**
  - Each path’s score depends on its condition, user confirmations, and route effectiveness.

---

## 🧩 Core Concepts

| Term | Definition |
|------|-------------|
| **Trip** | A recorded biking session with GPS trajectory and optional weather data. |
| **Bike Path** | A route suitable for cycling, defined as either a proper bike lane or a low-traffic road. |
| **Status** | Qualitative measure of a path’s condition: *optimal*, *medium*, *sufficient*, *requires maintenance*, etc. |
| **Obstacle** | Any issue that affects cycling quality or safety (e.g., pothole, works). |
| **Publishable Information** | Data validated and approved by the user to be shared publicly. |
| **Path Score** | A composite measure used to rank alternative routes based on condition and effectiveness. |

---

## ⚙️ System Behavior

- **Data Collection:** Combines manual inputs, automatic sensing (GPS + IMU), and weather API data.  
- **Validation:** Users confirm or correct automatically detected events to avoid false positives.  
- **Merging:** Aggregates multiple user contributions considering data freshness and confirmation count.  
- **Visualization:** Displays paths and trip metrics through an intuitive map-based interface.  

---

## 🔒 Quality Goals

- **Accuracy:** Minimize false positives in automatic detection.  
- **Freshness:** Prefer recent and confirmed data.  
- **Usability:** Simple, mobile-friendly interface for quick recording and review.  
- **Privacy:** Explicit user consent and anonymization for published data.  
- **Performance:** Quick path search and visualization even on large datasets.  

---

## 📘 Documentation

The following documents are maintained in the repository:

- **RASD** – *Requirements Analysis and Specification Document*  
- **DD** – *Design Document*  

---

## 🧾 License

This project is intended for educational purposes and is released under the **MIT License**.

---

> “Built by cyclists, for cyclists — making every ride safer and smarter.”
