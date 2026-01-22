#ifndef MT25016_PART_B_WORKER_H
#define MT25016_PART_B_WORKER_H

#include <stdio.h>
#include <stdlib.h>
#include <time.h>

typedef struct {
    int loop_count;
} thread_args_t;

// Worker function prototypes
void* cpu_worker(void* arg);
void* mem_worker(void* arg);
void* io_worker(void* arg);

#endif
