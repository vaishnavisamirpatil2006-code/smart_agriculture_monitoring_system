# Khetmitra System Architecture

## Data Flow Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                      HARDWARE SENSORS                               │
│  (Arduino/ESP32/Raspberry Pi with DHT22, Soil Sensor, Light Sensor) │
└────────────────────────────┬────────────────────────────────────────┘
                             │
                             │ HTTP POST
                             │ JSON Data
                             ▼
┌─────────────────────────────────────────────────────────────────────┐
│                    KHETMITRA SERVER (Next.js)                       │
│                                                                     │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │          API ENDPOINTS (src/app/api/sensors/)              │   │
│  │                                                            │   │
│  │  POST /api/sensors          ← Receive sensor data         │   │
│  │  GET  /api/sensors          ← Get latest reading          │   │
│  │  GET  /api/sensors/history  ← Get all history             │   │
│  │  POST /api/sensors/mock     ← Generate test data          │   │
│  └────────────────────────────────────────────────────────────┘   │
│                             │                                       │
│                             ▼                                       │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │         DATA STORAGE & PROCESSING                          │   │
│  │                                                            │   │
│  │  global.latestSensorData  (Current readings)              │   │
│  │  global.sensorDataHistory (Historical data - last 100)    │   │
│  │                                                            │   │
│  │  [Optional] Firebase Firestore for persistence           │   │
│  └────────────────────────────────────────────────────────────┘   │
│                             │                                       │
└─────────────────────────────┼───────────────────────────────────────┘
                              │
                              │ API Fetch
                              │ Every 5 sec
                              ▼
┌─────────────────────────────────────────────────────────────────────┐
│                      FRONTEND (React/Next.js)                       │
│                                                                     │
│  ┌──────────────────┐  ┌──────────────────┐  ┌─────────────────┐  │
│  │  Welcome Page    │  │  Auth Page       │  │  Dashboard      │  │
│  │  (Landing)       │  │  (Login/Register)│  │  (Main App)     │  │
│  └────────┬─────────┘  └────────┬─────────┘  └────────┬────────┘  │
│           │                     │                     │            │
│           └─────────────────────┴─────────────────────┘            │
│                                 │                                   │
│                                 ▼                                   │
│  ┌────────────────────────────────────────────────────────────┐   │
│  │        Dashboard Components (Real-time Updates)            │   │
│  │                                                            │   │
│  │  ┌──────────────┬──────────────┬──────────────────┐       │   │
│  │  │  Gauge Card  │  Gauge Card  │  Gauge Card      │  ...  │   │
│  │  │ Temperature  │  Humidity    │  Soil Moisture   │       │   │
│  │  └──────────────┴──────────────┴──────────────────┘       │   │
│  │                                                            │   │
│  │  ┌─────────────────────────────┬─────────────────────┐    │   │
│  │  │  Soil Moisture Trend Chart  │  Smart Advice Box  │    │   │
│  │  │  (Area Chart with history)  │  (AI Insights)     │    │   │
│  │  └─────────────────────────────┴─────────────────────┘    │   │
│  └────────────────────────────────────────────────────────────┘   │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                      WEB BROWSER (User)
                    http://localhost:3000
```

---

## Component Architecture

```
src/
│
├── app/
│   ├── page.js
│   │   ├─ WelcomePage.jsx      [Landing page]
│   │   ├─ AuthPage.jsx          [Login/Register]
│   │   └─ DashboardClient.jsx   [Main dashboard]
│   │
│   ├── test/page.js             [API Test Interface]
│   │
│   ├── api/sensors/
│   │   ├─ route.js              [POST/GET latest]
│   │   ├─ history/route.js      [GET history]
│   │   └─ mock/route.js         [POST test data]
│   │
│   └── layout.js               [Root layout]
│
├── components/
│   ├─ WelcomePage.jsx          [√ Fixed - working inputs]
│   ├─ AuthPage.jsx             [√ Fixed - form fields]
│   ├─ DashboardClient.jsx      [Main dashboard]
│   ├─ GaugeCard.jsx            [Sensor gauge display]
│   ├─ SmartAdvice.jsx          [AI recommendations]
│   └─ SoilAreaChart.jsx        [Trend visualization]
│
├── hooks/
│   └─ useSensorData.js         [√ Updated - API fetching]
│
└── lib/
    └─ firebase.js              [Firebase config (optional)]
```

---

## Real-Time Data Update Flow

```
┌─────────────────┐
│  Hardware      │
│  Sends Sensor  │
│  Data (HTTP)   │
└────────┬────────┘
         │
         │ POST JSON
         ▼
┌──────────────────────────┐
│ /api/sensors (route.js)  │
│                          │
│ - Parse JSON             │
│ - Validate data          │
│ - Store in memory        │
│ - Return success/error   │
└───────────┬──────────────┘
            │
            │ Update global
            │ variables
            ▼
┌──────────────────────────┐
│ Dashboard Component      │
│                          │
│ useSensorData() hook     │
│ - Polls every 5 seconds  │
│ - Fetches /api/sensors   │
│ - Updates state          │
└───────────┬──────────────┘
            │
            ▼
┌──────────────────────────┐
│ Gauge Cards & Charts     │
│ - Re-render with new     │
│   data                   │
│ - Animate transitions    │
│ - Display & live trends  │
└──────────────────────────┘
            │
            ▼
         [USER SEES UPDATES]
```

---

## API Request/Response Examples

### Request: Send Sensor Data
```
POST /api/sensors
Content-Type: application/json

{
  "temperature": 28.5,
  "humidity": 65,
  "soilMoisture": 52,
  "sunlight": 78,
  "farmId": "farm-001",
  "sensorId": "esp32-01",
  "timestamp": "2026-02-16T10:30:00Z"
}
```

### Response: Success
```json
{
  "success": true,
  "message": "Sensor data received",
  "data": {
    "temperature": 28.5,
    "humidity": 65,
    "soilMoisture": 52,
    "sunlight": 78,
    "farmId": "farm-001",
    "sensorId": "esp32-01",
    "timestamp": "2026-02-16T10:30:00Z",
    "receivedAt": "2026-02-16T10:30:00.123Z"
  }
}
```

### Response: Error
```json
{
  "error": "Missing required sensor data"
}
```

---

## Update Cycle (Dashboard)

```
┌──────────────────┐
│  Component      │
│  Mounts         │
└────────┬─────────┘
         │
         │ useEffect dependencies
         │ []
         ▼
┌──────────────────────────────┐
│ Fetch Initial Data           │
│                              │
│ 1. fetchSensorData()         │
│ 2. fetchSensorHistory()      │
│ 3. addMockData()  [for demo] │
└────────┬─────────────────────┘
         │
         │ Set state
         ▼
┌──────────────────────────────┐
│ Component Re-renders         │
│ Display gauge cards          │
│ Display trend chart          │
│ Display smart advice         │
└────────┬─────────────────────┘
         │
         │ Every 5 seconds
         ▼
┌──────────────────────────────┐
│ Poll API (setInterval)       │
│                              │
│ - fetchSensorData() again    │
│ - addMockData() again        │
│ - Update state               │
└────────┬─────────────────────┘
         │
         │ If mounted & data changed
         ▼
┌──────────────────────────────┐
│ Re-render with new data      │
│ Smooth animations            │
│ Visual updates               │
└────────┬─────────────────────┘
         │
         │ Next 5 seconds
         ▼
      [REPEAT]
```

---

## Authentication & Session Flow

```
┌──────────────────┐
│  User visits     │
│  localhost:3000  │
└────────┬─────────┘
         │
         ▼
┌────────────────────────────────┐
│ Check localStorage             │
│ isAuthenticated = true?        │
└────┬─────────────────┬─────────┘
     │ Yes             │ No
     │                 │
     ▼                 ▼
┌──────────────┐   ┌──────────────────┐
│  Dashboard   │   │  Welcome Page    │
│  (if auth)   │   │  [Landing]       │
└──────────────┘   └────────┬─────────┘
                            │
                   ┌────────┴────────┐
                   │                 │
                   ▼                 ▼
             ┌──────────┐      ┌──────────┐
             │  Login   │      │ Register │
             │  Page    │      │  Page    │
             └────┬─────┘      └────┬─────┘
                  │                 │
                  └────────┬────────┘
                           │
                    [Form submitted]
                           │
                           ▼
                  ┌─────────────────┐
                  │ localStorage    │
                  │ isAuthenticated │
                  │ = "true"        │
                  └────────┬────────┘
                           │
                           ▼
                  ┌─────────────────┐
                  │  Redirect to    │
                  │  Dashboard      │
                  └─────────────────┘
```

---

## Testing Architecture

```
┌──────────────────────────────────────────┐
│         TESTING OPTIONS                  │
└────────────┬─────────────────────────────┘
             │
    ┌────────┼────────┬──────────┐
    │        │        │          │
    ▼        ▼        ▼          ▼
┌────────┐ ┌────────┐ ┌──────┐ ┌──────┐
│ Test   │ │ Batch  │ │Shell │ │ curl │
│ Page   │ │ Script │ │Script│ │Cmds  │
│ /test  │ │.bat    │ │.sh   │ │      │
└───┬────┘ └───┬────┘ └──┬───┘ └──┬───┘
    │          │        │        │
    │ Visual   │Menu    │Menu    │CLI
    │ Form     │Driven  │Driven  │
    └──────────┴────────┴────────┘
             │
             │ All send to
             ▼
┌──────────────────────────────┐
│   API Endpoints              │
│ /api/sensors (POST/GET)      │
│ /api/sensors/history (GET)   │
│ /api/sensors/mock (POST)     │
└──────────────────────────────┘
```

---

## Deployment Options

```
Development (Current)          Production Options
└─ localhost:3000  ─┐
                    │
    ┌───────────────┼──────────────┬──────────────┬──────────────┐
    │               │              │              │              │
    ▼               ▼              ▼              ▼              ▼
Next.js Dev    Vercel         AWS Amplify     Firebase Host    Docker
(npm run dev)  (Recommended)   (EC2 + RDS)     (Cloud Run)      (Custom)
                  - Easy        - Full Control - Serverless   - Maximum Control
                  - Free tier   - Scalable     - Auto-scale  - Self-hosted
                  - Auto-deploy - Expensive   - Cost-opt     - DevOps needed
```

---

## Color & Design System

```
Dark Green Theme (Khetmitra Brand)
│
├─ Primary Dark Green:    #1f6b3f  (Headers, buttons)
├─ Medium Dark Green:     #4a7c64  (Secondary text)
├─ Light Accent Green:    #95cb94  (Borders, inputs)
├─ Background Green:      #f0fdf4  (Page background)
│
├─ Status Colors:
│  ├─ Optimal (Green):    #10b981
│  ├─ Warning (Yellow):   #fbbf24
│  └─ Critical (Red):     #ef4444
│
└─ Typography:
   ├─ Headings:    Bold
   ├─ Body:        Regular
   └─ Code:        Monospace
```

---

## Error Handling Flow

```
┌──────────────────┐
│  API Receives    │
│  Request         │
└────────┬─────────┘
         │
         ▼
┌──────────────────────────┐
│ Validate Data            │
│ - All fields present?    │
│ - Valid data types?      │
│ - Values in range?       │
└────┬──────────────────┬──┘
     │ Valid            │ Invalid
     │                  │
     ▼                  ▼
┌────────────┐     ┌──────────────┐
│ Store Data │     │ Return Error │
│ Success    │     │ 400/500 Code │
│ Response   │     │ Error Message│
└────────────┘     └──────────────┘
     │                  │
     └──────────┬───────┘
                │
                ▼
         [Browser receives]
         │
         ├─ Success: Update state
         └─ Error: Show message
```

---

**Diagram created**: February 16, 2026  
**Version**: 1.0.0  
**Status**: ✅ All systems documented and functional
