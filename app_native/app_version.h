#pragma once
// The app's version, as android/app/build.gradle's versionName says it (the credits show it): change the two together
#define MH4U_APP_VERSION "1.0.3.1"
// The app's name, as the credits, the settings' files and the chat say it
#if defined(_WIN32) || (defined(__linux__) && !defined(__ANDROID__))
#define MH4U_APP_NAME "MH4U for PC"
#else
#define MH4U_APP_NAME "MH4U for Android"
#endif
