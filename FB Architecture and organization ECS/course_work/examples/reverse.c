// reverse.c
#include <stdio.h>

int 
main ( void ) {
  // Boolean logic
  printf( "~1: %d\n", !(1) );
  printf( "~2: %d\n", !(0) );

  // Boolean math

  /**
   *  10000 -> 16
   *  -----
   *  111...01111 -> -0x11 -> -17
   */
  printf( "~16: %d\n", ~16 );

  /**
   * 10100 -> 21
   * -----
   * 111...01011 -> -0x15 -> -21
   */
  printf( "~20: %d\n", ~20 );
}
