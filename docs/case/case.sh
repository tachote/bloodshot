#!/bin/sh
# An invented case. `sh case.sh` writes a picture per command, and `bloodshot film case.sh -o case.mp4` tells them all.

bloodshot orders.py -n 8-18 -o 1-code.png \
  --note 'request.args.get => The email comes from the address, and nobody checks it' \
  --note "'{email}' => It goes into the query as it came"

bloodshot http exchange.http -o 2-http.png \
  --note "request:OR%20'1'='1 => Ana asks for an email that closes the quote and adds a condition" \
  --note 'response:"count": 4812 => She gets the orders of every customer'

bloodshot term session.txt -t 'ops@shop' -o 3-term.png \
  --note "OR '1'='1' => The log has the query that ran, with her condition in it" \
  --note 'line:4 => 4812 is the whole table'

bloodshot page orders.png --url 'https://shop.example.com/orders?email=x%27+OR+%271%27%3D%271' -o 4-page.png \
  --note '1386,24,216,34 => The session is still hers' \
  --note '48,246,1554,403 => The site shows her the orders of others'
