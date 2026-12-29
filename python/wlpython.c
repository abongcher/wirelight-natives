/*
 * libwlpython.so: Wirelight's launcher for the embedded CPython (Apache-2.0).
 * Built against the packaged Python's own headers, so the PyConfig layout always
 * matches. Sets the Python home and sys.executable explicitly (a non-empty
 * sys.executable keeps CPython's Android support from redirecting stdout/stderr to
 * logcat), then runs the command line like the `python3` program would.
 */
#define PY_SSIZE_T_CLEAN
#include <Python.h>
#include <stdio.h>

__attribute__((visibility("default")))
int wl_python_main(const char *home, const char *exe, int argc, char **argv) {
    PyStatus st;
    PyConfig c;
    PyConfig_InitPythonConfig(&c);
    st = PyConfig_SetBytesString(&c, &c.home, home);
    if (PyStatus_Exception(st)) goto fail;
    st = PyConfig_SetBytesString(&c, &c.executable, exe);
    if (PyStatus_Exception(st)) goto fail;
    st = PyConfig_SetBytesString(&c, &c.program_name, exe);
    if (PyStatus_Exception(st)) goto fail;
    st = PyConfig_SetBytesArgv(&c, argc, argv);
    if (PyStatus_Exception(st)) goto fail;
    st = Py_InitializeFromConfig(&c);
    PyConfig_Clear(&c);
    if (PyStatus_Exception(st)) goto fail_noclear;
    return Py_RunMain();
fail:
    PyConfig_Clear(&c);
fail_noclear:
    if (PyStatus_IsExit(st)) return st.exitcode;
    fprintf(stderr, "python: %s%s%s\n", st.func ? st.func : "", st.func ? ": " : "", st.err_msg ? st.err_msg : "initialisation failed");
    return 1;
}
