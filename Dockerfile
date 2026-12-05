FROM golang:1.27.3-alpine AS base

RUN mkdir /opt/app

WORKDIR /opt/app

COPY . .

RUN go build -o /opt/app/golang_course ./cmd

FROM alpine:3.23.2 AS run

WORKDIR /app

COPY --from=base /opt/app/golang_course .

CMD ["/app/golang_course"]