# Khetmitra Smart Agriculture Monitoring System
## Database & Real-Time Sensor Integration Guide

### ✅ What's Been Set Up

1. **Fixed Input Fields** - All form inputs (email, password, farm name) are now fully functional
2. **API Endpoints** - Three endpoints created for sensor data management:
   - `POST /api/sensors` - Receive real sensor data from hardware
   - `GET /api/sensors` - Get latest sensor reading
   - `GET /api/sensors/history` - Get sensor history for charts
   - `POST /api/sensors/mock` - Generate test data

3. **Real-Time Updates** - Dashboard fetches new data every 5 seconds

---

### 📡 Connecting Real Hardware Sensors

Your hardware sensors (Arduino, Raspberry Pi, etc.) should POST sensor data to:
```
POST http://your-server.com/api/sensors
Content-Type: application/json

{
  "temperature": 28.5,
  "humidity": 65,
  "soilMoisture": 55,
  "sunlight": 80,
  "farmId": "farm-001",
  "sensorId": "sensor-001",
  "timestamp": "2026-02-16T10:30:00Z"
}
```

**Required Fields:**
- `temperature` (°C, number)
- `humidity` (%, 0-100)
- `soilMoisture` (%, 0-100)
- `sunlight` (%, 0-100)

**Optional Fields:**
- `farmId` (default: "default")
- `sensorId` (default: "sensor-001")
- `timestamp` (default: current time)

---

### 🔌 Hardware Integration Examples

#### Arduino with WiFi Shield / ESP32
```cpp
#include <WiFi.h>
#include <HTTPClient.h>

const char* ssid = "YOUR_WIFI_SSID";
const char* password = "YOUR_WIFI_PASSWORD";
const char* serverUrl = "http://your-domain.com/api/sensors";

void setup() {
  Serial.begin(115200);
  WiFi.begin(ssid, password);
  
  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }
  Serial.println("WiFi connected");
}

void loop() {
  // Read sensor values
  float temperature = readTemperatureSensor();  // DHT22, DS18B20, etc.
  float humidity = readHumiditySensor();        // DHT22
  float soilMoisture = readSoilMoisture();      // Capacitive/Resistive sensor
  float sunlight = readLightSensor();           // LDR or photodiode

  // Send to Khetmitra
  if (WiFi.status() == WL_CONNECTED) {
    HTTPClient http;
    http.begin(serverUrl);
    http.addHeader("Content-Type", "application/json");

    String payload = "{\"temperature\":" + String(temperature, 1) + 
                     ",\"humidity\":" + String(humidity, 1) + 
                     ",\"soilMoisture\":" + String(soilMoisture, 1) + 
                     ",\"sunlight\":" + String(sunlight, 1) + 
                     ",\"farmId\":\"farm-001\",\"sensorId\":\"esp32-01\"}";

    int httpCode = http.POST(payload);
    http.end();
  }

  delay(5000);  // Send data every 5 seconds
}
```

#### Raspberry Pi with Python
```python
import requests
import json
import time
from datetime import datetime

# Sensor reading functions
def read_dht22():
    # Use Adafruit_DHT library
    import Adafruit_DHT
    humidity, temperature = Adafruit_DHT.read_retry(Adafruit_DHT.DHT22, 4)
    return temperature, humidity

def read_soil_moisture():
    # Using ADC (ADS1115) for analog sensor
    from Adafruit_ADS1x15 import ADS1115
    ads = ADS1115()
    value = ads.read_adc(0, gain=1)
    return (value / 1000) * 100  # Convert to percentage

def read_light_sensor():
    # Using GPIO and light sensor
    import RPi.GPIO as GPIO
    GPIO.setmode(GPIO.BCM)
    # Read LDR value
    return 75  # Replace with actual reading

# Configuration
API_URL = "http://your-domain.com/api/sensors"
FARM_ID = "farm-001"
SENSOR_ID = "rpi-sensor-01"

def send_sensor_data(temperature, humidity, soil_moisture, sunlight):
    payload = {
        "temperature": round(temperature, 1),
        "humidity": round(humidity, 1),
        "soilMoisture": round(soil_moisture, 1),
        "sunlight": round(sunlight, 1),
        "farmId": FARM_ID,
        "sensorId": SENSOR_ID,
        "timestamp": datetime.utcnow().isoformat() + "Z"
    }
    
    try:
        response = requests.post(API_URL, json=payload, timeout=10)
        if response.status_code == 200:
            print(f"✓ Data sent: {payload}")
        else:
            print(f"✗ Error: {response.status_code}")
    except Exception as e:
        print(f"✗ Connection error: {e}")

# Main loop
if __name__ == "__main__":
    while True:
        try:
            temp, humidity = read_dht22()
            soil = read_soil_moisture()
            light = read_light_sensor()
            
            send_sensor_data(temp, humidity, soil, light)
            time.sleep(5)  # Send every 5 seconds
        except Exception as e:
            print(f"Error: {e}")
            time.sleep(5)
```

---

### 🧪 Testing the API

#### Using curl (Command Line)
```bash
# Test POST - Send sensor data
curl -X POST http://localhost:3000/api/sensors \
  -H "Content-Type: application/json" \
  -d '{
    "temperature": 27.5,
    "humidity": 62,
    "soilMoisture": 52,
    "sunlight": 78,
    "farmId": "farm-001"
  }'

# Test GET - Get latest sensor reading
curl http://localhost:3000/api/sensors

# Test GET - Get sensor history
curl http://localhost:3000/api/sensors/history

# Test POST - Generate mock data
curl -X POST http://localhost:3000/api/sensors/mock
```

#### Using JavaScript/fetch
```javascript
// Send sensor data
async function sendSensorData(temp, humidity, soil, sunlight) {
  const response = await fetch('/api/sensors', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      temperature: temp,
      humidity: humidity,
      soilMoisture: soil,
      sunlight: sunlight,
      farmId: 'farm-001'
    })
  });
  const data = await response.json();
  console.log('Response:', data);
}

// Call it
sendSensorData(28.5, 65, 55, 80);

// Get latest reading
async function getLatestReading() {
  const response = await fetch('/api/sensors');
  const data = await response.json();
  console.log('Latest:', data);
}

// Get history
async function getHistory() {
  const response = await fetch('/api/sensors/history');
  const data = await response.json();
  console.log('History:', data);
}
```

---

### 📊 Data Visualization

The dashboard automatically updates every 5 seconds with:
- **Gauge Cards**: Real-time temperature, humidity, soil moisture, sunlight
- **Area Chart**: Soil moisture trend over time
- **Smart Advice**: AI-powered recommendations based on sensor data

---

### 🚀 Next Steps

1. **Deploy**: Push to production (Vercel, AWS, etc.)
2. **Configure Hardware**: Update the ESP32/Raspberry Pi code with your server URL
3. **Firebase Integration** (Optional): For better data persistence:
   - Create Firebase project
   - Add credentials to `.env.local`
   - API will automatically save to Firestore

4. **Mobile App**: Build companion React Native app

---

### ⚙️ API Response Examples

**Successful POST Response:**
```json
{
  "success": true,
  "message": "Sensor data received",
  "data": {
    "temperature": 27.5,
    "humidity": 62,
    "soilMoisture": 52,
    "sunlight": 78,
    "farmId": "farm-001",
    "sensorId": "sensor-001",
    "timestamp": "2026-02-16T10:30:00Z",
    "receivedAt": "2026-02-16T10:30:00.123Z"
  }
}
```

**Error Response:**
```json
{
  "error": "Missing required sensor data"
}
```

---

### 💾 Data Storage

Currently, sensor data is stored in-memory (in global variables). For production:

**Option 1: Firebase Firestore (Recommended)**
```javascript
// Already configured in /src/lib/firebase.js
// Requires Firebase credentials in .env.local
```

**Option 2: PostgreSQL/MongoDB**
```javascript
// Modify /api/sensors route to use your database
const query = 'INSERT INTO sensor_readings (temp, humidity, ...) VALUES (...)';
```

**Option 3: Cloud Services**
- AWS DynamoDB
- Google Cloud Datastore
- Azure Cosmos DB

---

### 📝 Troubleshooting

**Issue**: Cannot type in form fields
- ✅ **Fixed**: Updated input styling with proper focus states

**Issue**: No data showing on dashboard
- Check browser console for errors
- Ensure `/api/sensors` endpoint is accessible
- Verify hardware is sending data to correct URL

**Issue**: Data not persisting after server restart
- Use Firebase/Database for persistence
- Currently using in-memory storage (for demo only)

---

### 📞 Support

For more information on setting up specific sensors, check the hardware documentation or visit:
- Arduino Forums: https://forum.arduino.cc
- Raspberry Pi Docs: https://www.raspberrypi.com/documentation
- Khetmitra Docs: Your server documentation
