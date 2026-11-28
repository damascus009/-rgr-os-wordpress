FROM alpine:3.22
RUN apk add --no-cache openssl
COPY renew-loop.sh /renew-loop.sh
CMD ["sh", "/renew-loop.sh"]
