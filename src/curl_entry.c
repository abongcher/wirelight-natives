/*
 * Wirelight natives - exported entry points added to libcurl.so.
 *
 *   wirelight_curl_main()       the complete, unmodified curl command-line tool
 *                               (its main() is compiled as curl_tool_main_impl)
 *   wirelight_natives_version() release string, checked by the app after download
 *
 * SPDX-License-Identifier: Apache-2.0
 */
int curl_tool_main_impl(int argc, char *argv[]);

#define WL_EXPORT __attribute__((visibility("default")))

WL_EXPORT int wirelight_curl_main(int argc, char *argv[]) {
    return curl_tool_main_impl(argc, argv);
}

WL_EXPORT const char *wirelight_natives_version(void) {
    return WIRELIGHT_NATIVES_VERSION;
}
