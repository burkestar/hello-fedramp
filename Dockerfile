FROM golang:1.23-alpine AS build
WORKDIR /src
COPY main.go .
RUN go mod init hello-world && go build -o /hello-world main.go

FROM gcr.io/distroless/static-debian12
COPY --from=build /hello-world /hello-world
CMD ["/hello-world"]
