#!/bin/sh
# same.sh PROGRAM FOLDER: the stored test programs are those that the oracle writes.
for name in arithmetic division theory long; do
  "$1" $name >"$2/$name" || exit 1
  cmp "$2/$name" tests/$name/Main.ob || exit 1
done
