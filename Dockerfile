# syntax=docker/dockerfile:1
FROM golang:1.26.5@sha256:2005724102f45917a63e9d092fc0e4ea56ea575048ce147caad5f5f61502c365 AS build
WORKDIR /src
COPY app/go.mod ./
COPY app/main.go ./
# GOFIPS140=v1.0.0 pins the CMVP-validated Go Cryptographic Module. "latest"
# tracks the in-development stdlib snapshot, not a validated module.
ENV CGO_ENABLED=0 GOOS=linux GOFIPS140=v1.0.0
RUN go build -trimpath -ldflags="-s -w" -o /out/server .

FROM gcr.io/distroless/static-debian12:nonroot@sha256:f5b485ea962d9bd1186b2f6b3a061191539b905b82ec395de78cbfae51f20e35
COPY --from=build /out/server /server
USER nonroot:nonroot
EXPOSE 8443
ENTRYPOINT ["/server"]
