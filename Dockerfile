FROM golang:1.27.3-alpine AS base

RUN mkdir /opt/app

WORKDIR /opt/app

COPY . .

FROM alpine:3.23.2 AS run

WORKDIR /app

COPY --from=base /opt/app/golang_course .

CMD ["/app/golang_course"]