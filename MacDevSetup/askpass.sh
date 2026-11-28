#!/bin/sh
# SUDO_ASKPASS helper: sudo reads the password from this dialog. Nothing is stored or logged.
# Cancel exits non-zero, so sudo gives up.
exec /usr/bin/osascript \
    -e 'text returned of (display dialog "Mac Dev Setup needs your administrator password to continue." default answer "" with hidden answer with title "Mac Dev Setup" with icon caution)'
