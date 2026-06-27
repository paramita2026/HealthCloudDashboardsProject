# Salesforce Health Cloud — Experience Site Dashboards

> Custom Lightning Web Components (LWC) dashboards built for a **Salesforce Health Cloud Experience Site**, giving healthcare managers a real-time operational view of cases, patient care programs, and clinical observations — all surfaced inside a Customer Account Portal.

---

## Table of Contents

- [Project Overview](#project-overview)
- [Solution Design](#solution-design)
- [Components](#components)
- [Data Model](#data-model)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Deployment Guide](#deployment-guide)
- [Adding to the Experience Site](#adding-to-the-experience-site)

---

## Project Overview

This project delivers two manager-facing LWC dashboard components deployed to an Experience Site (Customer Account Portal template) built on **Salesforce Health Cloud**.

| Dashboard | Purpose |
|-----------|---------|
| **Case Management Dashboard** | Tracks clinical case statuses, escalations, and oldest open cases |
| **Patient Care Program Dashboard** | Monitors enrollments, care program distribution, care requests, and clinical observations |

Both dashboards include **click-to-navigate** functionality — clicking any record row opens the full Salesforce record detail page within the Experience Site.

---

## Solution Design

```
┌─────────────────────────────────────────────────────────────────┐
│               paramitaHealthCare Experience Site                │
│                  (Customer Account Portal)                      │
│                                                                 │
│  ┌──────────────────────────┐  ┌──────────────────────────┐    │
│  │  caseManagementDashboard │  │ patientCareProgramDashboard│   │
│  │  ──────────────────────  │  │  ──────────────────────── │   │
│  │  ▪ KPI Tiles (4)         │  │  ▪ KPI Tiles (4)          │   │
│  │  ▪ Cases by Status Chart │  │  ▪ Enrollees by Program   │   │
│  │  ▪ Escalated Cases Table │  │  ▪ Care Requests Table     │   │
│  │    └─ Click → Record     │  │    └─ Click → Record       │   │
│  └────────────┬─────────────┘  │  ▪ Observations Table      │   │
│               │                │    └─ Click → Record        │   │
│               │                └──────────────┬──────────────┘   │
│               │                               │                  │
└───────────────┼───────────────────────────────┼──────────────────┘
                │  @wire (Apex)                 │  @wire (Apex)
                ▼                               ▼
┌───────────────────────────┐   ┌──────────────────────────────────┐
│  CaseDashboardController  │   │  PatientCareProgramController     │
│  ─────────────────────── │   │  ──────────────────────────────  │
│  getCaseSummary()         │   │  getProgramSummary()             │
│  getEscalatedCases()      │   │  getRecentCareRequests()         │
└────────────┬──────────────┘   │  getRecentObservations()         │
             │                  └─────────────┬────────────────────┘
             │                                │
             ▼                                ▼
┌────────────────────────────────────────────────────────────────┐
│                  Salesforce Health Cloud Objects                │
│                                                                │
│   Case  │  CareProgramEnrollee  │  CareProgram  │  CareRequest │
│                    CareObservation                             │
└────────────────────────────────────────────────────────────────┘
```

### Architecture Decisions

| Decision | Rationale |
|----------|-----------|
| `@wire` with `cacheable=true` | Read-only dashboard data — caching reduces Apex calls and improves load time |
| Wrapper classes in Apex | Type-safe response objects instead of raw Maps; easier to maintain |
| `NavigationMixin` | Standard Salesforce navigation pattern — works correctly inside Experience Site context |
| CSS horizontal bar chart | No external libraries needed; renders inside Experience Site sandbox without CSP issues |
| Lazy `isLoaded` flag | All wire adapters must resolve before the UI renders, preventing partial/flickering states |

---

## Components

### 1. `caseManagementDashboard`

**Purpose:** Real-time case management overview for healthcare managers.

**Features:**
- **4 KPI tiles** — Total Cases, Open Cases, Escalated, Closed
- **Horizontal bar chart** — Cases grouped by clinical status (New, Nurse Review, MD Review, Clinical Review, Admin Review, Decision, Escalated, Closed) with colour-coded bars
- **Escalated Cases table** — Sorted oldest-first, showing Case #, Subject, Priority, Owner, and Created Date
- **Click-to-navigate** — Case Number is a clickable link that opens the Case record detail page

**Apex Controller:** `CaseDashboardController`
| Method | Returns |
|--------|---------|
| `getCaseSummary()` | KPI counts + status breakdown with bar percentages |
| `getEscalatedCases()` | Up to 10 oldest escalated cases |

---

### 2. `patientCareProgramDashboard`

**Purpose:** Patient enrollment and clinical activity overview for care program managers.

**Features:**
- **4 KPI tiles** — Active Enrollees, Care Programs, Care Requests, Total Observations
- **Enrollees by Care Program bar chart** — Colour-coded bars showing patient distribution across programs
- **Recent Care Requests table** — Member name, request name, date; click request name to open record
- **Recent Clinical Observations table** — Patient, observation name, value, colour-coded status (Final / Registered / Preliminary); click observation name to open record

**Apex Controller:** `PatientCareProgramController`
| Method | Returns |
|--------|---------|
| `getProgramSummary()` | KPI counts + enrollees grouped by care program |
| `getRecentCareRequests()` | 10 most recent care requests with member name |
| `getRecentObservations()` | 10 most recent clinical observations with patient and value |

---

## Data Model

| Salesforce Object | Used For |
|-------------------|----------|
| `Case` | Case KPIs and status breakdown |
| `CareProgram` | Total programs count |
| `CareProgramEnrollee` | Active enrollee count and program distribution |
| `CareRequest` | Recent care requests pipeline |
| `CareObservation` | Recent clinical observations trend |

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Lightning Web Components (LWC), SLDS |
| Navigation | `lightning/navigation` — `NavigationMixin` |
| Backend | Apex (`with sharing`, `@AuraEnabled cacheable=true`) |
| Platform | Salesforce Health Cloud, Experience Cloud |
| Site Template | Customer Account Portal |
| API Version | v67.0 |
| Dev Tooling | Salesforce CLI (`sf`), VS Code + Salesforce Extension Pack |
| Version Control | Git / GitHub |

---

## Project Structure

```
force-app/main/default/
│
├── classes/
│   ├── CaseDashboardController.cls          # Apex for Case dashboard
│   ├── CaseDashboardController.cls-meta.xml
│   ├── PatientCareProgramController.cls     # Apex for Care Program dashboard
│   └── PatientCareProgramController.cls-meta.xml
│
└── lwc/
    ├── caseManagementDashboard/
    │   ├── caseManagementDashboard.html     # KPI tiles + bar chart + table
    │   ├── caseManagementDashboard.js       # Wire adapters + NavigationMixin
    │   ├── caseManagementDashboard.css      # KPI, bar chart, badge styles
    │   └── caseManagementDashboard.js-meta.xml
    │
    └── patientCareProgramDashboard/
        ├── patientCareProgramDashboard.html # KPI tiles + bar chart + tables
        ├── patientCareProgramDashboard.js   # Wire adapters + NavigationMixin
        ├── patientCareProgramDashboard.css  # KPI, bar chart, link styles
        └── patientCareProgramDashboard.js-meta.xml
```

---

## Deployment Guide

### Prerequisites
- Salesforce CLI installed (`sf --version`)
- Authenticated org with Health Cloud and Experience Cloud enabled
- ExperienceBundle Metadata API enabled (`Setup → Digital Experiences → Settings`)

### Steps

**1. Clone the repository**
```bash
git clone https://github.com/paramita2026/HealthCloudDashboardsProject.git
cd HealthCloudDashboardsProject
```

**2. Authenticate your org**
```bash
sf org login web --alias myOrg
```

**3. Deploy the Apex controllers**
```bash
sf project deploy start \
  --source-dir force-app/main/default/classes/CaseDashboardController.cls \
  --source-dir force-app/main/default/classes/PatientCareProgramController.cls \
  --target-org myOrg
```

**4. Deploy the LWC components**
```bash
sf project deploy start \
  --source-dir force-app/main/default/lwc/caseManagementDashboard \
  --source-dir force-app/main/default/lwc/patientCareProgramDashboard \
  --target-org myOrg
```

---

## Adding to the Experience Site

1. Go to **Setup → Digital Experiences → All Sites**
2. Click **Builder** next to your Experience Site
3. Navigate to the **Home** page
4. In the left component panel, search for:
   - `caseManagementDashboard`
   - `patientCareProgramDashboard`
5. Drag each component onto the page
6. Click **Publish**

---

## Author

**Paramita Bhattacharya**
GitHub: [@paramita2026](https://github.com/paramita2026)