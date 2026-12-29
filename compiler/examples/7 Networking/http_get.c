/* http_get - a tiny HTTP client with sockets (plain http:// only).
 * Usage:  run http_get.c example.com /  */
#include <netdb.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>

int main(int argc, char *argv[]) {
    const char *host = argc > 1 ? argv[1] : "example.com";
    const char *path = argc > 2 ? argv[2] : "/";
    struct addrinfo hints = {0}, *res;
    hints.ai_socktype = SOCK_STREAM;
    int rc = getaddrinfo(host, "80", &hints, &res);
    if (rc) { fprintf(stderr, "%s: %s\n", host, gai_strerror(rc)); return 1; }

    int s = socket(res->ai_family, res->ai_socktype, res->ai_protocol);
    if (s < 0 || connect(s, res->ai_addr, res->ai_addrlen) != 0) { perror("connect"); return 1; }
    freeaddrinfo(res);

    char req[512];
    int n = snprintf(req, sizeof req, "GET %s HTTP/1.0\r\nHost: %s\r\nUser-Agent: lantern-c\r\n\r\n", path, host);
    write(s, req, (size_t)n);

    char buf[4096];
    ssize_t got;
    long total = 0;
    while ((got = read(s, buf, sizeof buf)) > 0) {
        if (total < 1500) fwrite(buf, 1, (size_t)(got < 1500 - total ? got : 1500 - total), stdout);
        total += got;
    }
    close(s);
    printf("\n... %ld bytes received\n", total);
    return 0;
}
