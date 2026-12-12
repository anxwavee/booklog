#!/bin/sh
grep -rl "package:http" lib/ | grep -v -E '^lib/core/api/|_repository\.dart$'
exit 0
