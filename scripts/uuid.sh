#!/bin/bash
#
# Generate a UUID.
#
set -e

docker run --rm dcycle/drupal:12 /bin/bash -c 'cat /proc/sys/kernel/random/uuid'
