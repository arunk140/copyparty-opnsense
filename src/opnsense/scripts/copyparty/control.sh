#!/bin/sh

PIDFILE="/var/run/copyparty.pid"
CONFIGFILE="/usr/local/etc/copyparty/copyparty.conf"
PYTHON_EXECUTABLE="/usr/local/bin/python3"
PYTHON_SERVICE="/usr/local/opnsense/scripts/copyparty/copyparty-sfx.py"
LOGFILE="/var/log/copyparty.log"
DATADIR="/usr/local/share/copyparty"

mkdir -p $(dirname ${CONFIGFILE})

case "$1" in
start)
    mkdir -p ${DATADIR}
    chown -R nobody:nobody ${DATADIR}
    echo "--- Attempting to start service at $(date) ---" >> ${LOGFILE}
    if [ -f $PIDFILE ] && ps -p $(cat $PIDFILE) > /dev/null; then
        echo "Copyparty is already running." >> ${LOGFILE}
        exit 1
    fi
    echo "Starting Copyparty..." >> ${LOGFILE}
    export PRTY_CONFIG=${CONFIGFILE}

    daemon -u nobody -p ${PIDFILE} ${PYTHON_EXECUTABLE} ${PYTHON_SERVICE} >> ${LOGFILE} 2>&1 
    # echo $! > $PIDFILE
    sleep 1
    if [ -f $PIDFILE ]; then
        echo "Copyparty started with PID $(cat $PIDFILE)." >> ${LOGFILE}
    else
        echo "Copyparty failed to start. Check logs for errors." >> ${LOGFILE}
    fi
    ;;
stop)
    if [ ! -f $PIDFILE ]; then
        echo "Copyparty is not running."
        exit 1
    fi
    echo "Stopping Copyparty..."
    kill $(cat $PIDFILE)
    sleep 2
    rm -f $PIDFILE
    ;;
status)
    if [ -f $PIDFILE ] && ps -p $(cat $PIDFILE) > /dev/null; then
        echo '{"status":"running"}'
    else
        if [ -f $PIDFILE ]; then
            rm $PIDFILE
        fi
        echo '{"status":"stopped"}'
    fi
    ;;
esac

