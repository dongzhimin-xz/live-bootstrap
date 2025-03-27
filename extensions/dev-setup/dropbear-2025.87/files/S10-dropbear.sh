#!/usr/bin/env bash


PIDFILE=/run/dropbear.pid

case "$1" in
    start)
        dropbear -R -P $PIDFILE
        # -R: Generate hostkeys
        # -P: Write pid to file
        ;;
    stop)
        if [ -f $PIDFILE ]; then
            kill $(cat $PIDFILE)
            timer=10
            while [ $timer -gt 0 ]; do
                sleep 1
                if ! [ -f $PIDFILE ] || ! [ -f /proc/$(cat $PIDFILE) ]; then
                    break
                fi
                timer=$((timer - 1))
            done
            if [ $timer -eq 0 ] && [ -f $PIDFILE ]; then
                kill -9 $(cat $PIDFILE)
            fi
            rm -f $PIDFILE
        fi
        ;;
    *)
        echo "Usage: $0 {start|stop}"
        exit 1
        ;;
esac
