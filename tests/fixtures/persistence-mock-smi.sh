#!/bin/sh
case "$*" in
  '--query-gpu=uuid,name --format=csv,noheader,nounits')
    printf '%s\n' 'GPU-12345678-abcd, Quadro P620' 'GPU-abcdef12-abcd, GeForce GTX 1650' ;;
  '-i GPU-12345678-abcd -pm 1') [ "${MOCK_FAIL_GPU:-}" != 1 ] || { echo 'unsupported' >&2; exit 1; }; printf '%s\n' 'enabled' ;;
  '-i GPU-12345678-abcd --query-gpu=persistence_mode --format=csv,noheader,nounits') printf '%s\n' 'Enabled' ;;
  '-i GPU-abcdef12-abcd -pm 1') printf '%s\n' 'enabled' ;;
  '-i GPU-abcdef12-abcd --query-gpu=persistence_mode --format=csv,noheader,nounits') printf '%s\n' 'Enabled' ;;
  *) echo "unexpected invocation: $*" >&2; exit 1 ;;
esac
