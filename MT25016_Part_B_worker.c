#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <fcntl.h>
#include <unistd.h>
#include <math.h>
#include "MT25016_Part_B_worker.h" 

#define N 128
#define MEM_SIZE (32 * 1024 * 1024)
#define IO_BUF_SIZE (1024 * 1024)

void* cpu_worker(void* arg) {
    thread_args_t* args = (thread_args_t*) arg;
    int loop_count = args->loop_count;
    
    // HEAVY MATH implementation to ensure 100% CPU usage
    volatile double heavy_math = 0.0;
    
    for (int iter = 0; iter < loop_count; iter++) {
        for (int i = 0; i < 2000; i++) { 
             heavy_math += sin(i) * tan(i) + sqrt(i + 1.0);
        }
    }
    return NULL;
}

void* mem_worker(void* arg) {
    thread_args_t* args = (thread_args_t*) arg;
    int loop_count = args->loop_count;
    
    char* buffer = (char*)malloc(MEM_SIZE);
    if (!buffer) return NULL;
    
    for (int iter = 0; iter < loop_count; iter++) {
        // Write pass
        for (size_t i = 0; i < MEM_SIZE; i += 64) buffer[i] = (char)(i + iter);
        
        // Read pass (Volatile to prevent optimization)
        volatile long long sum = 0;
        for (size_t i = 0; i < MEM_SIZE; i += 64) sum += buffer[i];
    }
    
    free(buffer);
    return NULL;
}

void* io_worker(void* arg) {
    thread_args_t* args = (thread_args_t*) arg;
    int loop_count = args->loop_count;
    
    char* buffer = (char*)malloc(IO_BUF_SIZE);
    if (!buffer) return NULL;
    memset(buffer, 'A', IO_BUF_SIZE);
    
    char filename[256];
    sprintf(filename, "/tmp/io_worker_%d_%lu.dat", getpid(), (unsigned long)pthread_self());

    int fd = open(filename, O_CREAT | O_RDWR | O_TRUNC, 0644);
    if (fd < 0) { free(buffer); return NULL; }
    
    for (int i = 0; i < loop_count; i++) {
        if (write(fd, buffer, IO_BUF_SIZE) != IO_BUF_SIZE) break;
        fsync(fd);
        lseek(fd, 0, SEEK_SET);
        if (read(fd, buffer, IO_BUF_SIZE) != IO_BUF_SIZE) break;
        lseek(fd, 0, SEEK_SET);
    }
    
    close(fd);
    unlink(filename);
    free(buffer);
    return NULL;
}
