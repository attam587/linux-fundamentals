# Day 08 – Args Demo

Parses command line flags with `getopts` and `case`, using a pretend deploy command. It only prints the result, nothing is deployed.

- Flags with a value (`-e prod`), without a value (`-n`), and repeatable (`-t web -t v2`)
- Combined flags (`-nv`) and a counter (`-vv`)
- Defaults when a flag is not given
- Checks every value and prints clear errors to stderr

## Usage

```bash
./args-demo.sh shop-api                                 # all defaults
./args-demo.sh -e prod -r 3 -t web -t v2 shop-api       # flags with values
./args-demo.sh -nvv -e staging shop-api                 # combined flags
./args-demo.sh -h                                       # help
```

Flags go before the app name. Exit codes: `0` OK or help, `2` wrong usage.

Runs on Linux and macOS.

## What I learned

- In `getopts ":e:n"`, a `:` after a letter means the flag needs a value, which arrives in `$OPTARG`
- A `:` at the start turns on silent mode, so I can handle a missing value (`:`) and an unknown flag (`\?`) myself
- `shift $((OPTIND - 1))` removes the parsed flags, so `$1` is the first normal argument
- `getopts` stops at the first argument that is not a flag, so flags after the app name are not parsed
- `getopts` has no long options. Adding `-:` to the option string is a trick to catch `--help`
- `getopts` does not check values: `-e -n` sets the environment to `-n`, so validation is needed
- Asking for help is not an error, so `-h` exits with 0
- `>&2` sends errors to stderr, so they stay out of pipes and files
