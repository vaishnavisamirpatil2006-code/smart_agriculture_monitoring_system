#!/bin/bash
# Quick test script for Khetmitra Sensor API
# This shell script sends test data to the sensor API

while true; do
  clear
  echo "============================================"
  echo "  Khetmitra Sensor API Test Script"
  echo "============================================"
  echo ""
  echo "Choose an option:"
  echo "1. Send custom sensor data"
  echo "2. Get latest readings"
  echo "3. Get sensor history"
  echo "4. Add random mock data"
  echo "5. Open test page in browser"
  echo "6. Exit"
  echo ""
  read -p "Enter your choice (1-6): " choice

  case $choice in
    1)
      echo ""
      read -p "Temperature (°C) [default: 28.5]: " temp
      temp=${temp:-28.5}
      read -p "Humidity (%) [default: 65]: " humidity
      humidity=${humidity:-65}
      read -p "Soil Moisture (%) [default: 52]: " soil
      soil=${soil:-52}
      read -p "Sunlight (%) [default: 78]: " sunlight
      sunlight=${sunlight:-78}
      read -p "Farm ID [default: farm-001]: " farmId
      farmId=${farmId:-farm-001}

      echo ""
      echo "Sending data..."
      curl -X POST http://localhost:3000/api/sensors \
        -H "Content-Type: application/json" \
        -d "{\"temperature\":$temp,\"humidity\":$humidity,\"soilMoisture\":$soil,\"sunlight\":$sunlight,\"farmId\":\"$farmId\"}"
      echo ""
      echo "✓ Data sent successfully!"
      read -p "Press Enter to continue..."
      ;;

    2)
      echo ""
      echo "Fetching latest sensor data..."
      curl http://localhost:3000/api/sensors | json_pp
      echo ""
      read -p "Press Enter to continue..."
      ;;

    3)
      echo ""
      echo "Fetching sensor history..."
      curl http://localhost:3000/api/sensors/history | json_pp
      echo ""
      read -p "Press Enter to continue..."
      ;;

    4)
      echo ""
      echo "Adding mock data..."
      curl -X POST http://localhost:3000/api/sensors/mock | json_pp
      echo ""
      echo "✓ Mock data added!"
      read -p "Press Enter to continue..."
      ;;

    5)
      echo ""
      echo "Opening test page in default browser..."
      open http://localhost:3000/test
      read -p "Press Enter to continue..."
      ;;

    6)
      echo ""
      echo "Thank you for using Khetmitra!"
      echo ""
      exit 0
      ;;

    *)
      echo "Invalid choice. Please try again."
      read -p "Press Enter to continue..."
      ;;
  esac
done
