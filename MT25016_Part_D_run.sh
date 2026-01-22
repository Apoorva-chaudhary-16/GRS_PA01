#!/bin/bash

# Part D: Measure scaling with varying number of workers
# Change LOOP_COUNT based on your roll number's last digit

CSV_D="MT25016_Part_D_results.csv"
LOOP_COUNT=6000  # Adjust: last_digit_of_rollno * 1000

# Detect available CPUs
TOTAL_CPUS=$(nproc)
echo "System has $TOTAL_CPUS CPU cores"

# CPU mask for all cores
CPU_MASK="0-$((TOTAL_CPUS-1))"

# Worker configurations
declare -a FORK_WORKERS=(2 3 4 5)
declare -a PTHREAD_WORKERS=(2 3 4 5 6 7 8)
declare -a WORKER_TYPES=("cpu" "mem" "io")

echo "========================================="
echo "PART D: Scaling Analysis"
echo "========================================="
echo "CPU Mask: $CPU_MASK (All cores: $TOTAL_CPUS)"
echo ""

# Create CSV header
echo "program,worker_type,num_workers,time_sec" > "$CSV_D"

# Test fork with varying workers
echo "Testing FORK scaling..."
for worker_type in "${WORKER_TYPES[@]}"; do
    for workers in "${FORK_WORKERS[@]}"; do
        echo "  fork + $worker_type with $workers workers"
        
        # Warm up
        taskset -c $CPU_MASK ./fork $worker_type $workers $LOOP_COUNT > /dev/null 2>&1
        sleep 0.3
        
        # Actual measurement
        start=$(date +%s.%N)
        taskset -c $CPU_MASK ./fork $worker_type $workers $LOOP_COUNT > /dev/null 2>&1
        end=$(date +%s.%N)
        
        time=$(echo "$end - $start" | bc)
        echo "fork,$worker_type,$workers,$time" >> "$CSV_D"
        
        echo "    Time: ${time}s"
        rm -f /tmp/io_worker_*.dat 2>/dev/null
        sleep 0.3
    done
done

echo ""
echo "Testing PTHREAD scaling..."
for worker_type in "${WORKER_TYPES[@]}"; do
    for workers in "${PTHREAD_WORKERS[@]}"; do
        echo "  pthread + $worker_type with $workers workers"
        
        # Warm up
        taskset -c $CPU_MASK ./pthread $worker_type $workers $LOOP_COUNT > /dev/null 2>&1
        sleep 0.3
        
        # Actual measurement
        start=$(date +%s.%N)
        taskset -c $CPU_MASK ./pthread $worker_type $workers $LOOP_COUNT > /dev/null 2>&1
        end=$(date +%s.%N)
        
        time=$(echo "$end - $start" | bc)
        echo "pthread,$worker_type,$workers,$time" >> "$CSV_D"
        
        echo "    Time: ${time}s"
        rm -f /tmp/io_worker_*.dat 2>/dev/null
        sleep 0.3
    done
done

echo ""
echo "========================================="
echo "✓ Part D completed!"
echo "========================================="
echo "Results saved to: $CSV_D"
echo ""
cat "$CSV_D"