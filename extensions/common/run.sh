#!/usr/bin/env bash

set -euxo pipefail

rm -rf /steps.bak
mv /steps /steps.bak
mkdir /steps

cp -r /steps.bak/{helpers.sh,env,bootstrap.cfg} /steps/
cp -r $(dirname $0)/. /steps/
if [ -f /steps.bak/bootstrap.cfg.bak ]; then
    cp -f /steps.bak/bootstrap.cfg.bak /steps/bootstrap.cfg
fi
cp /steps/bootstrap.cfg /steps/bootstrap.cfg.bak

for var in UPDATE_CHECKSUMS JOBS INTERACTIVE; do
    if ! [ -z "${!var-}" ]; then
        echo $var=${!var} >> /steps/bootstrap.cfg
    fi
done

# Clean up previous attempts
cd /steps
for pkg in *; do
    rm -f /external/repo/${pkg}_*.tar.bz2
done

/script-generator /steps/manifest
exec bash /steps/0.sh
