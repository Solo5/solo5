#include <sys/time.h>
#include <stdio.h>

int main()
{
    printf("#define TIMESTAMP_LEN %zu\n", sizeof(struct timeval));
    return 0;
}
