# builder
FROM golang:1.27.4-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS builder
RUN apk add --no-cache gcc musl-dev
WORKDIR /app
ENV CGO_ENABLED=1
COPY ./go.mod ./
COPY ./go.sum ./
RUN go mod download
RUN go mod verify
COPY ./main.go ./main.go
RUN go build -o main .

# final image
FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

LABEL org.opencontainers.image.source=https://github.com/krombel/conferencemapper
LABEL org.opencontainers.image.description="Jitsi Conferencemapper"
LABEL org.opencontainers.image.licenses=Apache-2.0

RUN mkdir -p /app/data && chown 10001:10001 /app/data
WORKDIR /app
COPY --from=builder /app/main .
USER 10001:10001

EXPOSE 8001
CMD ["/app/main", "-dbPath", "/app/data/conferencemapper.db"]