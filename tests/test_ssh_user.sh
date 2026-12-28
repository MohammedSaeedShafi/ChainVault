#!/bin/bash

# check that the backup user is set up correctly

# check 1
if id backup_user > /dev/null 2>&1; then
  echo "PASS: USER EXISTS"
else
  echo "FAIL: USER NOT EXIST"
fi

# check 2
if getent passwd backup_user | grep -q "/bin/bash"; then
  echo "PASS: SHELL IS BASH"
else
  echo "FAIL: SHELL IS NOT BASH"
fi


# check 3
if id -nG backup_user | grep -qw sudo; then
  echo "FAIL: USER IS IN SUDO GROUP"
else
  echo "PASS: NO SUDO RIGHTS"
fi

# check 4
if sshd -T | grep -qi "passwordauthentication yes";  then
  echo "PASS: PASSWORD LOGIN IS ON"
else
  echo "FAIL: PASSWORD LOGIN IS OFF"
fi
