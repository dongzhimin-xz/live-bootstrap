if [ -e /init ]; then
    cp -f /init /init.orig # init.bak is already used by script-generator.c
fi
