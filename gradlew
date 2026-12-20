#!/usr/bin/env sh
# Gradle wrapper bootstrap helper. Generate the official wrapper JAR with:
#   gradle wrapper --gradle-version 8.13
# Then use this script as usual.
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
if [ -f "$ROOT/gradle/wrapper/gradle-wrapper.jar" ]; then
  exec java -classpath "$ROOT/gradle/wrapper/gradle-wrapper.jar" org.gradle.wrapper.GradleWrapperMain "$@"
fi
if command -v gradle >/dev/null 2>&1; then
  exec gradle "$@"
fi
printf '%s\n' "Gradle is not installed and gradle-wrapper.jar is not present." \
  "Install Gradle 8.13, then run: gradle wrapper --gradle-version 8.13" \
  "After that, use ./gradlew as normal. See README.md."
exit 1
