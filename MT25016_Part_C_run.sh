#!/bin/bash

CSV_C="MT25016_Part_C_results.csv"
WORKERS=2

echo "program,worker_type,cpu_mask,time_sec,avg_cpu_percent,avg_rss_mb,avg_io_write_kb" > "$CSV_C"

# Safe cleanup
pkill -x fork
pkill -x pthread

# Detect available CPUs
TOTAL_CPUS=$(nproc)
declare -a CPU_MASKS=("0" "0-$((TOTAL_CPUS-1))")
declare -a CPU_LABELS=("Single-Core" "Multi-Core")

echo "========================================="
echo "PART C: System Measurements (2 Workers)"
echo "========================================="

for idx in "${!CPU_MASKS[@]}"; do
    mask="${CPU_MASKS[$idx]}"
    label="${CPU_LABELS[$idx]}"
    
    echo ""
    echo "Testing: $label (CPU mask: $mask)"
    echo "==========================================="

    for prog in "fork" "pthread"; do
        for worker_type in "cpu" "mem" "io"; do
            
            # --- DYNAMIC LOOP COUNT CONFIGURATION ---
            # Adjust these numbers so each task lasts 2-5 seconds
            case "$worker_type" in
                "cpu")
                    LOOP_COUNT=60000  # High count for fast math
                    ;;
                "mem")
                    LOOP_COUNT=6000   # Lower count for RAM access (approx 32GB total throughput)
                    ;;
                "io")
                    LOOP_COUNT=600    # Lowest count for Disk I/O (approx 500MB total write)
                    ;;
            esac
            # ----------------------------------------
            
            echo -n "  $prog + $worker_type ($LOOP_COUNT loops)... "
            
            # 1. Start System Monitoring
            iostat -d -k 1 > iostat.log 2>&1 & 
            PID_IO=$!
            
            top -b -d 0.2 > top.log 2>&1 &
            PID_TOP=$!
            
            # 2. Run the actual workload
            start_time=$(date +%s.%N)
            taskset -c "$mask" ./$prog $worker_type $WORKERS $LOOP_COUNT > /dev/null 2>&1 
            end_time=$(date +%s.%N)
            elapsed=$(echo "$end_time - $start_time" | bc)

            # 3. Stop Monitoring
            kill $PID_IO $PID_TOP 2>/dev/null
            wait $PID_IO $PID_TOP 2>/dev/null

            # 4. Parse Results
            stats=$(awk -v prog="$prog" '
                BEGIN { samples = 0; cpu_sum = 0; mem_sum = 0; }
                /top -/ { samples++ }
                $0 ~ prog {
                    cpu_sum += $9;
                    val = $6
                    if (val ~ /g$/) val = val * 1024 * 1024
                    else if (val ~ /m$/) val = val * 1024
                    else val = val 
                    mem_sum += val;
                }
                END {
                    if (samples > 0) {
                        printf "%.2f %.2f", cpu_sum/samples, (mem_sum/samples)/1024
                    } else {
                        print "0.00 0.00"
                    }
                }
            ' top.log)
            
            read avg_cpu avg_rss_mb <<< "$stats"

            avg_io=$(awk '
                /sd|nvme/ { 
                    sum += $4 
                    count++ 
                } 
                END { 
                    if (count > 0) print sum/count 
                    else print "0.00" 
                }
            ' iostat.log)

            # 5. Save and Print
            echo "$prog,$worker_type,$mask,$elapsed,$avg_cpu,$avg_rss_mb,$avg_io" >> "$CSV_C"
            echo "Time: ${elapsed}s | CPU: ${avg_cpu}% | RSS: ${avg_rss_mb} MB | IO: ${avg_io} kB/s"
            
            rm -f top.log iostat.log
            sleep 0.5
        done
    done
done