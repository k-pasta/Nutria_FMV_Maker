# The voting server as a container. Built from the repository's root (it
# needs the protocol package):
#   docker build -f server/Dockerfile -t nutria-fmv-voting .
#   docker run -p 8080:8080 nutria-fmv-voting
FROM dart:stable AS build
WORKDIR /src
COPY packages/nutria_fmv_protocol packages/nutria_fmv_protocol
COPY server server
WORKDIR /src/server
RUN mkdir -p /out && dart pub get && dart compile exe bin/server.dart -o /out/server

# Only the compiled program, what it needs to run, and the phone page.
FROM scratch
COPY --from=build /runtime/ /
COPY --from=build /out/server /app/server
COPY --from=build /src/server/web /app/web
WORKDIR /app
ENV PORT=8080 WEB_DIR=/app/web
EXPOSE 8080
CMD ["/app/server"]
