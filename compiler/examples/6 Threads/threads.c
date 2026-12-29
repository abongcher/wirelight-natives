/* threads - POSIX threads with a mutex-protected counter */
#include <pthread.h>
#include <stdio.h>

#define THREADS 4
#define STEPS 100000

static long counter;
static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;

static void *work(void *arg) {
    long id = (long)arg;
    for (int i = 0; i < STEPS; i++) {
        pthread_mutex_lock(&lock);
        counter++;
        pthread_mutex_unlock(&lock);
    }
    printf("thread %ld finished\n", id);
    return NULL;
}

int main(void) {
    pthread_t t[THREADS];
    for (long i = 0; i < THREADS; i++) pthread_create(&t[i], NULL, work, (void *)i);
    for (int i = 0; i < THREADS; i++) pthread_join(t[i], NULL);
    printf("counter = %ld (expected %d)\n", counter, THREADS * STEPS);
    return 0;
}
