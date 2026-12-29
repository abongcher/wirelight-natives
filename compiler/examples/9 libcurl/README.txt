libcurl examples
================
These are the official example programs from curl 8.24.0 (docs/examples), copied
unchanged. Copyright Daniel Stenberg and the curl contributors; curl license, see
"COPYING (curl license).txt".

libcurl, with HTTP/2, HTTPS (Mbed TLS), SFTP/SCP (libssh2) and zlib, is built into
Lantern C, so every example here compiles and runs on the phone with no extra setup:

    cd "~/Examples/9 libcurl"
    run simple.c
    run https.c
    run http2-download.c
    run getinmemory.c
    run websocket.c

Many examples point to example.com or placeholder servers (FTP, SMTP, IMAP ...).
Edit the URL, user name and password before running them against your own servers.
HTTPS certificates are checked against Android's system certificate store.
