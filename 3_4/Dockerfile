FROM docker:latest
RUN apk add --no-cache bash
WORKDIR /app

COPY builder.sh /app/

ENTRYPOINT [ "./builder.sh" ]