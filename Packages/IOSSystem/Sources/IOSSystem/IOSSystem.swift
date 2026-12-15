// Re-exports the C API of ios_system (ios_system(), ios_kill(), ios_setDirectoryURL(),
// thread_stdin/thread_stdout/thread_stderr, …). The command frameworks (files, shell, text,
// awk, tar, curl_ios) are loaded by ios_system on demand through commandDictionary.plist,
// which is a resource of the app.
@_exported import ios_system
