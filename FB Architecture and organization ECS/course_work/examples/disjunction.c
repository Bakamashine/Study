#include <stdio.h>
#include <stdint.h>

int main(void) {
    // Boolean logic

    printf("Boolean logic:\n");
    printf("0||0: %d\n", 0||0);
    printf("0||1: %d\n", 0||1);
    printf("1||0: %d\n", 1||0);
    printf("1||1: %d\n", 1||1);

    // Boolean math

    printf("Boolean math:\n");

    /*
      000 | 000 = 000
    */
    printf("0x00|0x00: %d\n", (int)(0x00 | 0x00));

    /*
      001 |  010  // -> 2+3 = 5

      001 -> 1
      010 -> 2
      ---
      011 -> 3
    */
    printf("0x01|0x02: %d\n", (int)(0x01 | 0x02));

    /*
      10000 | 100010   // -> 16+34 = 50

      010000   // -> 16
      100010   // -> 34
      ------
      110010   // -> 50
    */
    printf("%d\n", (int)(0x22 | 0x10));

    return 0;
}