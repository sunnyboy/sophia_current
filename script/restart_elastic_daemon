#!/bin/bash

PIDFILE="/tmp/elasticsearch.pid"


if [ -e $PIDFILE ]
then
  pid=`cat $PIDFILE`
  echo "Looks like elasticsearch is running. PID is $pid. Stopping elasticsearch."
  kill $pid
fi

printf "Starting elasticsearch... "
elasticsearch --config=./config/elasticsearch.yml -d -p $PIDFILE

sleep 2

if [ -e $PIDFILE ]
then
  pid=`cat $PIDFILE`
  echo "PID is $pid."
else
  echo
fi
