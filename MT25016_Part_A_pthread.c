#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <string.h>
#include "MT25016_Part_B_worker.h"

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
