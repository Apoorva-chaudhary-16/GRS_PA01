CC = gcc
CFLAGS = -Wall -Wextra -O2
LDFLAGS = -lpthread -lm

# Binaries
TARGETS = fork pthread

# Sources
FORK_SRC = MT25016_Part_A_fork.c
THREAD_SRC = MT25016_Part_A_pthread.c
WORKER_SRC = MT25016_Part_B_worker.c
WORKER_HDR = MT25016_Part_B_worker.h

.PHONY: all clean

all: $(TARGETS)

fork: $(FORK_SRC) $(WORKER_SRC) $(WORKER_HDR)
	$(CC) $(CFLAGS) -o fork $(FORK_SRC) $(WORKER_SRC) $(LDFLAGS)

pthread: $(THREAD_SRC) $(WORKER_SRC) $(WORKER_HDR)
	$(CC) $(CFLAGS) -o pthread $(THREAD_SRC) $(WORKER_SRC) $(LDFLAGS)

clean:
	rm -f $(TARGETS) *.o *.log