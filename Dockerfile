# syntax=docker/dockerfile:1
FROM golang:1.24 AS build
WORKDIR /src
COPY app/go.mod ./
COPY app/main.go ./
ENV CGO_ENABLED=0 GOOS=linux GOFIPS140=latest
RUN go build -trimpath -ldflags="-s -w" -o /out/server .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /out/server /server
USER nonroot:nonroot
EXPOSE 8443
ENTRYPOINT ["/server"]
