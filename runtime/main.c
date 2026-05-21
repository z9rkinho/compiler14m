#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

extern int64_t compiled_fn(int64_t arg);

int main(int argc, char** argv) {
  int64_t input = 7;
  if (argc > 1) {
    input = strtoll(argv[1], NULL, 10);
  }

  int64_t result = compiled_fn(input);
  printf("%" PRId64 "\n", result);
  return 0;
}
