#!/bin/bash

# CPU Load + Temperature Monitor for Raspberry Pi 5
# Author: ChatGPT (GPT-5)

### CONFIG ###
LOAD_DURATION=0        # 0 = run forever until Ctrl+C
STRESS_CORES=$(nproc)  # use all cores
TEMP_PATH="/sys/class/thermal/thermal_zone0/temp"

echo "----------------------------------------------"
echo " Raspberry Pi 5 CPU Load Test + Temp Monitor "
echo "----------------------------------------------"
echo "Stress Cores : $STRESS_CORES"
echo "Duration     : $([ $LOAD_DURATION -eq 0 ] && echo '∞ (until Ctrl+C)' || echo "$LOAD_DURATION sec")"
echo ""
sleep 1

# Check dependencies
if ! command -v stress-ng &> /dev/null; then
    echo "stress-ng not found. Install it first:"
    echo "sudo apt install stress-ng -y"
    exit 1
fi

# Start CPU load in background
echo "[+] Starting CPU stress test..."
stress-ng --cpu "$STRESS_CORES" --timeout "$LOAD_DURATION" --metrics-brief &
STRESS_PID=$!

echo "[+] Monitoring CPU temperature and frequency..."
echo "Press CTRL+C to stop."
echo ""

# Monitoring loop
while true; do
    if [[ -f $TEMP_PATH ]]; then
        RAW_TEMP=$(cat $TEMP_PATH)
        TEMP_C=$(printf "%.1f" "$(echo "$RAW_TEMP / 1000" | bc -l)")
    else
        TEMP_C="N/A"
    fi

    # CPU Frequency per core (Pi 5)
    FREQ=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq 2>/dev/null)
    FREQ_MHZ=$(printf "%.0f" "$(echo "$FREQ / 1000" | bc -l)")

    # Load average
    LOAD=$(uptime | awk -F'load average:' '{print $2}')

    echo "Temp: ${TEMP_C}°C | Freq: ${FREQ_MHZ} MHz | Load Avg: ${LOAD}"

    sleep 1
done

# Cleanup
trap "echo 'Stopping...'; kill $STRESS_PID 2>/dev/null; exit" INT TERM
