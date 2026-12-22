// conjuction.c
#include <stdio.h>

int
main ( void ) {
  // Boolean logic
  printf( "0&&0: %d\n", 0 && 0 );
  printf( "0&&1: %d\n", 0 && 1 );
  printf( "1&&0: %d\n", 1 && 0 );
  printf( "1&&1: %d\n", 1 && 1 );
	
  // Boolean math
  printf( "0&0: %d\n", (int)( 0x00 & 0x00 ) );

  /**
     0xC = 12
     0x22= 34

     001100 -> 12
     100010 -> 34
     ------
     000000  -> 0

  */
  printf( "0xC&0x22: %d\n", (int)(0xC & 0x22) );

  /**
     0x9C = 156
     0x116 = 278

    010011100 -> 156
    100010110 -> 278
    ---------
    000010100 -> 20
  */
  printf( "0x9C&0x116: %d\n", (int)(0x9C & 0x116) );
}
