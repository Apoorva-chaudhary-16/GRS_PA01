Assignment 2: Process vs Thread Performance Analysis
Student Name: Apoorva Chaudhary Roll Number: MT25016 System Configuration: 18 CPU Cores

(a) Analysis and Plots
Part C: System Measurements (2 Workers)
In this section, we compared the performance of fork (Processes) versus pthread (Threads) across three distinct workload types: CPU-bound, Memory-bound, and I/O-bound.

1. CPU-Bound Performance
Observation: Both fork and pthread achieved near 100% CPU utilization on a single core (masked). When allowed to run on all cores (Multi-Core), the CPU usage doubled (~195%), indicating that the operating system successfully scheduled the two workers on separate physical cores.

Comparison: pthread was slightly faster (2.62s) than fork (2.74s).

Reasoning: Threads share the same address space and have lower context-switching overhead compared to processes. However, since the task was computationally heavy (trigonometric calculations), the pure execution time dominated the creation overhead, resulting in similar performance.

2. Memory-Bound Performance
Observation: The memory worker allocated and filled approximately 64MB of data (RSS).

Comparison: pthread (11.1s) outperformed fork (12.7s) by roughly 13%.

Reasoning: Threads share the heap. While they worked on separate buffers, the memory management (allocation/deallocation) within the same process is often more efficient than the OS managing distinct page tables for separate processes (even with Copy-on-Write).

3. I/O-Bound Performance
Observation: The disk write throughput was high for both, reaching ~50 MB/s.

Comparison: fork (~53 MB/s) showed slightly higher throughput than pthread (~50 MB/s) in this specific run.

Reasoning: I/O performance is often bottlenecked by the kernel and disk controller. The slight advantage for fork could be due to less contention on the specific file descriptors or simply run-to-run variance in the disk scheduler.

(Figure 1: Comparison of Time, CPU Usage, and Memory RSS for Fork vs Pthread)

Part D: Scaling Analysis
In this section, we analyzed how the system performs as we increase the number of workers from 2 to 8.

1. CPU Scaling
Trend: As workers increased, execution time remained relatively stable or increased slightly.

Analysis: Since the system has 18 cores, adding more CPU workers (up to 8) did not cause significant resource contention. Each worker found a free core, allowing near-linear scaling (parallel execution).

2. Memory Scaling
Trend: Execution time increased significantly as workers increased (e.g., Fork went from 36s to 62s).

Analysis: This indicates Memory Bandwidth Saturation. Even though we have many CPU cores, they all share the same RAM bus. As more workers try to read/write memory simultaneously, they block each other, leading to a bottleneck.

3. I/O Scaling
Trend: This showed the worst scaling behavior. Time doubled from 74s (2 workers) to 153s (5 workers).

Analysis: The Disk I/O channel is a shared resource with limited throughput. Adding more workers simply increases the queue depth at the disk controller, causing linear (or worse) degradation in performance.

(Figure 2: Execution time trends as number of workers increases)

(Figure 3: Speedup factor relative to baseline)

(b) AI Usage Declaration
I hereby declare that Artificial Intelligence tools (Google Gemini) were used in the completion of this assignment.

Scope of Usage:

Script Debugging: AI was used to identify issues with top command sampling rates where short-lived processes (process duration < 0.1s) were not being captured correctly.

Logic Correction: AI suggested replacing simple matrix multiplication with complex trigonometric functions (sin, tan) and volatile variables to prevent compiler optimization (-O2) from eliminating the workload.

Data Parsing: AI assisted in writing the awk scripts within run_part_C.sh to correctly parse top and iostat logs and calculate averages for RSS and CPU %.

All code logic, C implementation of workers, and final analysis text were reviewed and understood by me.

(c) Github Repository
URL: [Insert Your Github Link Here]

(Note: Please push your code, scripts, and this report to a public or private repository as required by your submission guidelines.)