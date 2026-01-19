#!/bin/bash
# Helper script to run the public tests
if command -v swipl &> /dev/null; then
    swipl -s testes_publicos.plt -g run_tests -t halt
elif [ -f "/opt/homebrew/bin/swipl" ]; then
    /opt/homebrew/bin/swipl -s testes_publicos.plt -g run_tests -t halt
else
    echo "Error: SWI-Prolog ('swipl') is not installed or not in your PATH."
    echo "Please install SWI-Prolog to run the tests."
fi
