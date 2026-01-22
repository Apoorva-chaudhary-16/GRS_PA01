#!/bin/bash

# This script creates all the necessary project files

echo "Setting up project files..."
echo ""

# Create common.h
cat > common.h << 'EOF'
#ifndef COMMON_H
#define COMMON_H

#include <stdio.h>
#include <stdlib.h>
#include <time.h>

typedef struct {
    int loop_count;
} thread_args_t;

// Worker functions
void* cpu_worker(void* arg);
void* mem_worker(void* arg);
void* io_worker(void* arg);

#endif
EOF
echo "✓ Created common.h"

# Create workers.c
cat > workers.c << 'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <fcntl.h>
#include <unistd.h>
#include "common.h"

#define N 128
#define MEM_SIZE (32 * 1024 * 1024)
#define IO_BUF_SIZE (1024 * 1024)

void* cpu_worker(void* arg) {
    thread_args_t* args = (thread_args_t*) arg;
    int loop_count = args->loop_count;
    
    double *A = malloc(N * N * sizeof(double));
    double *B = malloc(N * N * sizeof(double));
    double *C = malloc(N * N * sizeof(double));
    
    if (!A || !B || !C) {
        fprintf(stderr, "Memory allocation failed in cpu_worker\n");
        return NULL;
    }

    for (int i = 0; i < N * N; i++) {
        A[i] = 1.0 + (i % 100) / 100.0;
        B[i] = 2.0 + (i % 100) / 100.0;
        C[i] = 0.0;
    }
    
    for (int iter = 0; iter < loop_count; iter++) {
        for (int i = 0; i < N; i++) {
            for (int j = 0; j < N; j++) {
                double sum = 0.0;
                for (int k = 0; k < N; k++) {
                    sum += A[i*N + k] * B[k*N + j];
                }
                C[i*N + j] = sum;
            }
        }
    }
    
    free(A);
    free(B);
    free(C);
    return NULL;
}

void* mem_worker(void* arg) {
    thread_args_t* args = (thread_args_t*) arg;
    int loop_count = args->loop_count;
    
    char* buffer = malloc(MEM_SIZE);
    if (!buffer) {
        fprintf(stderr, "Memory allocation failed in mem_worker\n");
        return NULL;
    }
    
    for (int iter = 0; iter < loop_count; iter++) {
        for (size_t i = 0; i < MEM_SIZE; i += 64) {
            buffer[i] = (char)(i + iter);
        }
        
        volatile long long sum = 0;
        for (size_t i = 0; i < MEM_SIZE; i += 64) {
            sum += buffer[i];
        }
    }
    
    free(buffer);
    return NULL;
}

void* io_worker(void* arg) {
    thread_args_t* args = (thread_args_t*) arg;
    int loop_count = args->loop_count;
    
    char* buffer = malloc(IO_BUF_SIZE);
    if (!buffer) {
        fprintf(stderr, "Memory allocation failed in io_worker\n");
        return NULL;
    }
    
    memset(buffer, 'A', IO_BUF_SIZE);
    
    char filename[256];
    sprintf(filename, "/tmp/io_worker_%d_%lu.dat", getpid(), (unsigned long)pthread_self());

    int fd = open(filename, O_CREAT | O_RDWR | O_TRUNC, 0644);
    if (fd < 0) {
        perror("Failed to open file");
        free(buffer);
        return NULL;
    }
    
    for (int i = 0; i < loop_count; i++) {
        ssize_t written = write(fd, buffer, IO_BUF_SIZE);
        if (written != IO_BUF_SIZE) {
            perror("Write failed");
            break;
        }
        
        fsync(fd);
        lseek(fd, 0, SEEK_SET);
        
        ssize_t bytes_read = read(fd, buffer, IO_BUF_SIZE);
        if (bytes_read != IO_BUF_SIZE) {
            perror("Read failed");
            break;
        }
        
        lseek(fd, 0, SEEK_SET);
    }
    
    close(fd);
    unlink(filename);
    free(buffer);
    return NULL;
}
EOF
echo "✓ Created workers.c"

# Create fork.c
cat > fork.c << 'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <sys/wait.h>
#include "common.h"

int main(int argc, char* argv[]){
    if(argc < 4) {
        fprintf(stderr, "Usage: %s <type> <procs> <loops>\n", argv[0]);
        return 1;
    }
    
    char* type = argv[1];
    int n = atoi(argv[2]);
    int loop_count = atoi(argv[3]);
    
    thread_args_t args;
    args.loop_count = loop_count;

    for(int i = 0; i < n; i++){
        pid_t pid = fork();
        if(pid == 0){
            if(strcmp(type, "cpu") == 0) {
                cpu_worker(&args);
            } else if(strcmp(type, "mem") == 0) {
                mem_worker(&args);
            } else if(strcmp(type, "io") == 0) {
                io_worker(&args);
            }
            exit(0);
        } else if(pid < 0) {
            perror("fork failed");
            exit(1);
        }
    }
    
    for(int i = 0; i < n; i++) {
        wait(NULL);
    }
    
    return 0;
}
EOF
echo "✓ Created fork.c"

# Create pthread.c
cat > pthread.c << 'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <string.h>
#include "common.h"

int main(int argc, char* argv[]){
    if(argc < 4) {
        fprintf(stderr, "Usage: %s <type> <threads> <loops>\n", argv[0]);
        return 1;
    }
    
    char* worker_type = argv[1];
    int num_threads = atoi(argv[2]);
    int loop_count = atoi(argv[3]);
    
    thread_args_t args;
    args.loop_count = loop_count;

    pthread_t* threads = malloc(sizeof(pthread_t) * num_threads);
    
    for(int i = 0; i < num_threads; i++){
        void* (*func)(void*);
        
        if(strcmp(worker_type, "cpu") == 0) {
            func = cpu_worker;
        } else if(strcmp(worker_type, "mem") == 0) {
            func = mem_worker;
        } else if(strcmp(worker_type, "io") == 0) {
            func = io_worker;
        } else {
            fprintf(stderr, "Unknown worker type: %s\n", worker_type);
            return 1;
        }
        
        pthread_create(&threads[i], NULL, func, &args);
    }
    
    for(int i = 0; i < num_threads; i++) {
        pthread_join(threads[i], NULL);
    }
    
    free(threads);
    return 0;
}
EOF
echo "✓ Created pthread.c"

# Create Makefile
cat > Makefile << 'EOF'
CC = gcc
CFLAGS = -Wall -Wextra -O2
LDFLAGS = -lpthread -lm

TARGETS = fork pthread
SOURCES = workers.c
HEADERS = common.h

.PHONY: all clean help

all: $(TARGETS)

fork: fork.c $(SOURCES) $(HEADERS)
	$(CC) $(CFLAGS) -o fork fork.c $(SOURCES) $(LDFLAGS)

pthread: pthread.c $(SOURCES) $(HEADERS)
	$(CC) $(CFLAGS) -o pthread pthread.c $(SOURCES) $(LDFLAGS)

clean:
	rm -f $(TARGETS)
	rm -f /tmp/io_worker_*.dat
	rm -f *.csv *.log
	rm -rf plots/

help:
	@echo "Available targets:"
	@echo "  make              - Build both fork and pthread programs"
	@echo "  make clean        - Remove all generated files"
	@echo "  make help         - Show this help message"
EOF
echo "✓ Created Makefile"

echo ""
echo "================================="
echo "✓ Setup complete!"
echo "================================="
echo ""
echo "Next steps:"
echo "1. make              (compile programs)"
echo "2. ./run_part_C.sh   (run Part C)"
echo "3. ./run_part_D.sh   (run Part D)"
echo "4. python3 generate_plots.py  (create plots)"
echo ""