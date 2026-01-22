#!/usr/bin/env python3

import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
import sys
import os

# Set style
sns.set_style("whitegrid")
plt.rcParams['figure.figsize'] = (14, 10)

# Create plots directory
os.makedirs('plots', exist_ok=True)

# ==================== PART C ANALYSIS ====================
def plot_part_c():
    try:
        df = pd.read_csv('MT25016_Part_C_results.csv')
        
        # Normalize column names if needed (handle both old and new formats)
        df.columns = [c.lower() for c in df.columns]
        
        # Map generic names if old CSV format exists
        if 'time_sec' not in df.columns and 'timesec' in df.columns:
            df.rename(columns={'timesec': 'time_sec'}, inplace=True)
            
        fig, axes = plt.subplots(2, 3, figsize=(16, 10))
        fig.suptitle('Part C: System Metrics Comparison (2 Workers)', fontsize=16, fontweight='bold')
        
        # Plot 1: Execution Time Comparison
        ax = axes[0, 0]
        pivot = df.pivot_table(values='time_sec', index='worker_type', 
                               columns=['program', 'cpu_mask'], aggfunc='first')
        pivot.plot(kind='bar', ax=ax, color=['#1f77b4', '#ff7f0e', '#2ca02c', '#d62728'])
        ax.set_title('Execution Time', fontweight='bold')
        ax.set_ylabel('Time (seconds)')
        ax.set_xlabel('Worker Type')
        ax.legend(title='Config', fontsize=8)
        ax.grid(axis='y', alpha=0.3)
        
        # Plot 2: CPU Usage
        ax = axes[0, 1]
        pivot_cpu = df.pivot_table(values='avg_cpu_percent', index='worker_type',
                                    columns=['program', 'cpu_mask'], aggfunc='first')
        pivot_cpu.plot(kind='bar', ax=ax, color=['#1f77b4', '#ff7f0e', '#2ca02c', '#d62728'])
        ax.set_title('Average CPU Usage', fontweight='bold')
        ax.set_ylabel('CPU (%)')
        ax.set_xlabel('Worker Type')
        ax.legend().remove() # Reduce clutter
        ax.grid(axis='y', alpha=0.3)
        
        # Plot 3: Memory Usage (RSS)
        ax = axes[0, 2]
        # Check if we have rss or old memory percent
        mem_col = 'avg_rss_mb' if 'avg_rss_mb' in df.columns else 'avg_mem_percent'
        mem_label = 'RSS Memory (MB)' if 'avg_rss_mb' in df.columns else 'Memory (%)'
        
        pivot_mem = df.pivot_table(values=mem_col, index='worker_type',
                                    columns=['program', 'cpu_mask'], aggfunc='first')
        pivot_mem.plot(kind='bar', ax=ax, color=['#1f77b4', '#ff7f0e', '#2ca02c', '#d62728'])
        ax.set_title('Memory Usage', fontweight='bold')
        ax.set_ylabel(mem_label)
        ax.set_xlabel('Worker Type')
        ax.legend().remove()
        ax.grid(axis='y', alpha=0.3)
        
        # Plot 4: Fork vs Pthread Time (Single-Core)
        ax = axes[1, 0]
        df_single = df[df['cpu_mask'].astype(str).str.contains('0$|Single', regex=True)]
        if not df_single.empty:
            pivot_fork_pthread = df_single.pivot_table(values='time_sec', 
                                                        index='worker_type',
                                                        columns='program', aggfunc='first')
            pivot_fork_pthread.plot(kind='bar', ax=ax, color=['#1f77b4', '#ff7f0e'])
            ax.set_title('Fork vs Pthread (Single-Core)', fontweight='bold')
            ax.set_ylabel('Time (seconds)')
            ax.legend(title='Program')
            ax.grid(axis='y', alpha=0.3)
        
        # Plot 5: Fork vs Pthread Time (Multi-Core)
        ax = axes[1, 1]
        df_multi = df[df['cpu_mask'].astype(str).str.contains('-', regex=True) | df['cpu_mask'].str.contains('Multi')]
        if not df_multi.empty:
            pivot_fork_pthread_multi = df_multi.pivot_table(values='time_sec',
                                                             index='worker_type',
                                                             columns='program', aggfunc='first')
            pivot_fork_pthread_multi.plot(kind='bar', ax=ax, color=['#1f77b4', '#ff7f0e'])
            ax.set_title('Fork vs Pthread (Multi-Core)', fontweight='bold')
            ax.set_ylabel('Time (seconds)')
            ax.legend().remove()
            ax.grid(axis='y', alpha=0.3)
        
        # Plot 6: I/O Rate Comparison
        ax = axes[1, 2]
        io_col = 'avg_io_write_kb' if 'avg_io_write_kb' in df.columns else 'avg_io'
        if io_col in df.columns:
            pivot_io = df.pivot_table(values=io_col, index='worker_type',
                                       columns=['program', 'cpu_mask'], aggfunc='first')
            pivot_io.plot(kind='bar', ax=ax, color=['#1f77b4', '#ff7f0e', '#2ca02c', '#d62728'])
            ax.set_title('Disk Write Speed', fontweight='bold')
            ax.set_ylabel('Write (kB/s)')
            ax.legend().remove()
            ax.grid(axis='y', alpha=0.3)
        
        plt.tight_layout()
        plt.savefig('plots/part_c_analysis.png', dpi=300, bbox_inches='tight')
        print("✓ Part C plots saved to plots/part_c_analysis.png")
        plt.close()
        
    except Exception as e:
        print(f"Error generating Part C plots: {e}")
        import traceback
        traceback.print_exc()

# ==================== PART D ANALYSIS ====================
def plot_part_d():
    try:
        df = pd.read_csv('MT25016_Part_D_results.csv')
        # Ensure columns are lowercase
        df.columns = [c.lower() for c in df.columns]
        
        fig = plt.figure(figsize=(18, 12))
        fig.suptitle('Part D: Scaling Analysis with Varying Workers', fontsize=16, fontweight='bold')
        
        worker_types = ['cpu', 'mem', 'io']
        
        # Create subplots for each worker type
        for idx, worker in enumerate(worker_types):
            # Fork subplot
            ax = plt.subplot(3, 2, idx*2 + 1)
            df_fork = df[(df['program'] == 'fork') & (df['worker_type'] == worker)]
            if not df_fork.empty:
                df_fork_sorted = df_fork.sort_values('num_workers')
                ax.plot(df_fork_sorted['num_workers'], df_fork_sorted['time_sec'], 
                       marker='o', linewidth=2, markersize=8, color='#1f77b4')
                ax.set_title(f'Fork - {worker.upper()} Worker Scaling', fontweight='bold')
                ax.set_xlabel('Number of Processes')
                ax.set_ylabel('Execution Time (seconds)')
                ax.grid(True, alpha=0.3)
                ax.set_xticks(df_fork_sorted['num_workers'].unique())
            
            # Pthread subplot
            ax = plt.subplot(3, 2, idx*2 + 2)
            df_pthread = df[(df['program'] == 'pthread') & (df['worker_type'] == worker)]
            if not df_pthread.empty:
                df_pthread_sorted = df_pthread.sort_values('num_workers')
                ax.plot(df_pthread_sorted['num_workers'], df_pthread_sorted['time_sec'],
                       marker='s', linewidth=2, markersize=8, color='#ff7f0e')
                ax.set_title(f'Pthread - {worker.upper()} Worker Scaling', fontweight='bold')
                ax.set_xlabel('Number of Threads')
                ax.set_ylabel('Execution Time (seconds)')
                ax.grid(True, alpha=0.3)
                ax.set_xticks(df_pthread_sorted['num_workers'].unique())
        
        plt.tight_layout()
        plt.savefig('plots/part_d_scaling.png', dpi=300, bbox_inches='tight')
        print("✓ Part D scaling plots saved to plots/part_d_scaling.png")
        plt.close()
        
        # Combined comparison plot
        fig, axes = plt.subplots(1, 3, figsize=(16, 5))
        fig.suptitle('Part D: Fork vs Pthread Scaling Comparison', fontsize=14, fontweight='bold')
        
        for idx, worker in enumerate(worker_types):
            ax = axes[idx]
            df_fork = df[(df['program'] == 'fork') & (df['worker_type'] == worker)].sort_values('num_workers')
            df_pthread = df[(df['program'] == 'pthread') & (df['worker_type'] == worker)].sort_values('num_workers')
            
            if not df_fork.empty:
                ax.plot(df_fork['num_workers'], df_fork['time_sec'], 
                       marker='o', linewidth=2.5, markersize=8, label='Fork', color='#1f77b4')
            if not df_pthread.empty:
                ax.plot(df_pthread['num_workers'], df_pthread['time_sec'],
                       marker='s', linewidth=2.5, markersize=8, label='Pthread', color='#ff7f0e')
            
            ax.set_title(f'{worker.upper()} Worker Type', fontweight='bold')
            ax.set_xlabel('Number of Workers/Threads')
            ax.set_ylabel('Execution Time (seconds)')
            ax.legend(fontsize=10)
            ax.grid(True, alpha=0.3)
        
        plt.tight_layout()
        plt.savefig('plots/part_d_comparison.png', dpi=300, bbox_inches='tight')
        print("✓ Part D comparison plots saved to plots/part_d_comparison.png")
        plt.close()
        
    except Exception as e:
        print(f"Error generating Part D plots: {e}")

# ==================== SPEEDUP ANALYSIS ====================
def plot_speedup():
    try:
        df = pd.read_csv('MT25016_Part_D_results.csv')
        df.columns = [c.lower() for c in df.columns]
        
        # Calculate speedup (time with 1 worker as baseline - use 2 as approx baseline)
        baseline_workers = 2
        df_baseline = df[df['num_workers'] == baseline_workers].copy()
        df_baseline.rename(columns={'time_sec': 'baseline_time'}, inplace=True)
        
        df_speedup = df.merge(df_baseline[['program', 'worker_type', 'baseline_time']], 
                              on=['program', 'worker_type'])
        df_speedup['speedup'] = df_speedup['baseline_time'] / df_speedup['time_sec']
        
        fig, axes = plt.subplots(1, 3, figsize=(16, 5))
        fig.suptitle('Speedup Analysis (Baseline: 2 Workers)', fontsize=14, fontweight='bold')
        
        worker_types = ['cpu', 'mem', 'io']
        colors = {'fork': '#1f77b4', 'pthread': '#ff7f0e'}
        
        for idx, worker in enumerate(worker_types):
            ax = axes[idx]
            
            for prog in ['fork', 'pthread']:
                df_prog = df_speedup[(df_speedup['program'] == prog) & 
                                     (df_speedup['worker_type'] == worker)].sort_values('num_workers')
                if not df_prog.empty:
                    ax.plot(df_prog['num_workers'], df_prog['speedup'],
                           marker='o' if prog == 'fork' else 's', linewidth=2.5, 
                           markersize=8, label=prog.capitalize(), color=colors[prog])
            
            # Add ideal speedup line
            max_workers = 8
            ax.plot([2, max_workers], [1, max_workers/2], '--', color='gray', 
                   linewidth=2, label='Ideal (linear)')
            
            ax.set_title(f'{worker.upper()} Worker Type', fontweight='bold')
            ax.set_xlabel('Number of Workers/Threads')
            ax.set_ylabel('Speedup Factor')
            ax.legend(fontsize=10)
            ax.grid(True, alpha=0.3)
            ax.axhline(y=1, color='black', linestyle='-', linewidth=0.5)
        
        plt.tight_layout()
        plt.savefig('plots/speedup_analysis.png', dpi=300, bbox_inches='tight')
        print("✓ Speedup analysis plots saved to plots/speedup_analysis.png")
        plt.close()
        
    except Exception as e:
        print(f"Error generating speedup plots: {e}")

# Main execution
if __name__ == '__main__':
    print("Generating plots...")
    print("")
    
    if os.path.exists('MT25016_Part_C_results.csv'):
        plot_part_c()
    else:
        print("⚠ Part C CSV not found. Run run_part_C.sh first.")
    
    print("")
    
    if os.path.exists('MT25016_Part_D_results.csv'):
        plot_part_d()
        plot_speedup()
    else:
        print("⚠ Part D CSV not found. Run run_part_D.sh first.")
    
    print("")
    print("✓ All plots generated successfully!")
    print("Check the 'plots' directory for output files.")