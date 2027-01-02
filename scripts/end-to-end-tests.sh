#!/bin/bash
#
# Run end-to-end tests and keep track of markup and screenshots.
#

set -e

USER=admin
PASS=$(./scripts/uuid.sh)
echo 'Updating password for admin so our testbot knows how to login'

docker compose exec -T drupal /bin/bash -c '
USER_NAME=$(drush $DRUSHENV uinf --uid=1 --fields=name --format=json | php -r '\''
$data = json_decode(stream_get_contents(STDIN), true);
echo $data["1"]["name"] ?? "";
'\'')

echo "-------------------- username --------------------"
echo "$USER_NAME"

drush $DRUSHENV user:password "$USER_NAME" "'"$PASS"'"
'

echo 'Running our tests'
docker run -e DRUPALUSER=admin -e DRUPALMAIL="user+1@localhost.localdomain" -e DRUPALPASS="$PASS" --rm -v "$(pwd)"/tests/browser-tests:/app/test \
  --network starterkit_drupalsite_default \
  -v "$(pwd)"/do-not-commit/screenshots:/artifacts/screenshots \
  -v "$(pwd)"/do-not-commit/dom-captures:/artifacts/dom-captures \
  dcycle/browsertesting:4

BASE="$(pwd)"
echo "* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * "
echo " SEE YOUR SCREENSHOTS IN"
echo " $BASE/do-not-commit/screenshots/*"
echo " AND"
echo " $BASE/do-not-commit/dom-captures/*"
echo "* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * "
