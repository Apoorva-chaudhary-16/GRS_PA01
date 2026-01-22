#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <string.h>
#include <sys/wait.h>
#include "MT25016_Part_B_worker.h"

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
