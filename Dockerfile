# ── Stage 1: Build ────────────────────────────────────────────────────────────
FROM dart:stable AS build

WORKDIR /app
COPY pubspec.* ./
RUN dart pub get

COPY . .

# AOT-compile to a self-contained native binary
RUN dart compile exe bin/server.dart -o bin/server

# ── Stage 2: Minimal runtime ──────────────────────────────────────────────────
FROM scratch

# Dart runtime support files (libc, ICU, etc.)
COPY --from=build /runtime/ /

# SSL certificates — needed for HTTPS calls to note.com API etc.
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt

# Compiled binary
COPY --from=build /app/bin/server /app/bin/server

EXPOSE 8082

CMD ["/app/bin/server"]
