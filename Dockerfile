FROM golang:1.27.3-trixie AS build
WORKDIR /src
COPY go.mod ./
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags='-s -w' -o /out/unifi-os-backup ./cmd/unifi-os-backup

FROM gcr.io/distroless/static-debian13:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5
WORKDIR /backups
COPY --from=build /out/unifi-os-backup /usr/local/bin/unifi-os-backup
VOLUME ["/backups"]
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=5s CMD ["/usr/local/bin/unifi-os-backup", "healthcheck"]
ENTRYPOINT ["/usr/local/bin/unifi-os-backup"]
