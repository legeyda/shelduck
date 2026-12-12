#!/bin/sh
set -eu
# example using shelduck.

# load shelduck engine from url at runtime
shelduck_src="$(curl -fsSL https://raw.githubusercontent.com/legeyda/shelduck/refs/heads/main/shelduck.sh)"
eval "$shelduck_src"

# declare dependencies
shelduck https://raw.githubusercontent.com/legeyda/bobshell/refs/heads/main/base.sh

# use dependencies
bobshell_die 'shelduck works!'
