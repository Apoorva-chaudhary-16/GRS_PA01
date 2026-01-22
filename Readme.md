Process and Thread Performance Analysis
Roll Number: MT25016

Project Overview
This project analyzes and compares the performance of process-based (fork) and thread-based (pthread) approaches for executing CPU-bound, memory-bound, and I/O-bound workloads.

File Structure
All files reside in the root directory to comply with submission guidelines (no subfolders).

.
├── MT25016_Part_A_fork.c           # Part A: Fork-based driver program
├── MT25016_Part_A_pthread.c        # Part A: Pthread-based driver program
├── MT25016_Part_B_worker.c         # Part B: Worker implementation (CPU/Mem/IO)
├── MT25016_Part_B_worker.h         # Part B: Worker header file
├── MT25016_Part_C_run.sh           # Part C: System metrics measurement script
├── MT25016_Part_D_run.sh           # Part D: Scaling analysis script
├── MT25016_Part_C_plots.py         # Part C: Python script for visualization
├── MT25016_Part_C_results.csv      # Part C: Measurement results data
├── MT25016_Part_D_results.csv      # Part D: Measurement results data
├── MT25016_Part_C_plot_analysis.png    # Part C Analysis Plot
├── MT25016_Part_D_plot_scaling.png     # Part D Scaling Plot
├── MT25016_Part_D_plot_comparison.png  # Part D Comparison Plot
├── MT25016_Part_D_plot_speedup.png     # Part D Speedup Plot
├── MT25016_Report.pdf              # Final Assignment Report
├── Makefile                        # Build configuration
└── Readme.md                       # This file

Building the Project
Prerequisites
# Install required packages (Ubuntu/Debian)
sudo apt-get update
sudo apt-get install -y gcc make libpthread sysstat bc python3 python3-pip

# Install Python packages for plotting
pip3 install pandas matplotlib seaborn

Compilation
# Build both 'fork' and 'pthread' binaries
make

# Clean build artifacts (binaries, logs, temp files)
make clean

Running the Experiments
Part C: System Metrics with 2 Workers
Measures CPU%, RSS Memory (MB), and I/O (kB/s) metrics for 2 processes/threads on Single-Core vs Multi-Core.

chmod +x MT25016_Part_C_run.sh
./MT25016_Part_C_run.sh

Output: MT25016_Part_C_results.csv

Part D: Scaling Analysis
Measures execution time while varying the number of workers (2-5 for fork, 2-8 for pthread).

chmod +x MT25016_Part_D_run.sh
./MT25016_Part_D_run.sh

Output: MT25016_Part_D_results.csv

Generate Visualizations
Generates PNG plots from the CSV data.

# Ensure you have run Part C and Part D scripts first
python3 MT25016_Part_C_plots.py

Output: 4 PNG files generated in the root directory (e.g., MT25016_Part_C_plot_analysis.png).

Worker Functions
CPU Worker
Implementation: Uses complex trigonometric functions (sin, tan, sqrt) and volatile variables.

Purpose: Forces high CPU computation that cannot be optimized away by the compiler (-O2).

Characteristics: 100% CPU utilization on a single core.

Memory Worker
Implementation: Allocates 32MB buffer and performs stride-based read/writes.

Purpose: Stresses the RAM subsystem and cache hierarchy.

Characteristics: Memory bandwidth bound; uses RSS (Resident Set Size) metric.

I/O Worker
Implementation: Repeatedly writes 1MB buffers to disk, calls fsync, and reads back.

Purpose: Stresses Disk I/O and kernel system calls.

Characteristics: High I/O wait time; throughput measured in kB/s.

Configuration
You can adjust parameters inside the shell scripts (MT25016_Part_C_run.sh / _D_run.sh):

Loop Counts: The scripts use dynamic loop counts to ensure each test lasts 2-5 seconds:

CPU: 50,000+ loops (Fast math operations)

Mem: 1,000 loops (Slow RAM access)

I/O: 500 loops (Very slow Disk access)

Expected Results & Observations
Part C (System Metrics)
CPU Usage: Both fork and pthread achieve ~100% usage on a single core. pthread is slightly more efficient due to lower context switching overhead.

Memory Usage: fork shows slightly higher memory usage than pthread because threads share the heap and data segment, while processes have separate address spaces (Copy-On-Write reduces the initial impact).

IO: Both approaches saturate the disk write speed (~50MB/s).

Part D (Scaling)
CPU Scaling: Execution time remains relatively flat on multi-core (18 cores) because each new worker gets its own physical core (Parallelism).

Memory Scaling: Performance degrades (time increases) as more workers are added due to Memory Bus Saturation. The CPU cores compete for the same RAM bandwidth.

I/O Scaling: Performance degrades significantly. The disk is a shared resource; adding more workers just increases the queue depth.

Troubleshooting
1. pidstat or iostat not found: Run sudo apt-get install sysstat

2. Python plot errors: Ensure CSV files exist. If generate_plots.py fails, check if you have the required libraries: pip3 install pandas matplotlib seaborn.

3. "Text file busy" error: If you try to recompile while the program is running. Wait for the script to finish or run pkill -x fork; pkill -x pthread.