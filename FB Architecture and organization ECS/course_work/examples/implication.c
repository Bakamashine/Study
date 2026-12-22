// implication.c
#include <stdio.h>

int 
main ( void ) {
  // Default implication
  printf( "Default implication:\n" );
  printf( "0,0: %d\n", !0 || 0 );
  printf( "0,1: %d\n", !0 || 1 );
  printf( "1,0: %d\n", !1 || 0 );
  printf( "1,1: %d\n", !1 || 1 );

  // Reverse implication
  printf( "Reverse implication:\n" );
  printf( "0,0: %d\n", 0 || !0 );
  printf( "0,1: %d\n", 0 || !1 );
  printf( "1,0: %d\n", 1 || !0 );
  printf( "1,1: %d\n", 1 || !1 );

  // False default implication
  printf( "False default implication:\n" );
  printf( "0,0: %d\n", !( !0 || 0 ) );
  printf( "0,1: %d\n", !( !0 || 1 ) );
  printf( "1,0: %d\n", !( !1 || 0 ) );
  printf( "1,1: %d\n", !( !1 || 1 ) );

  // False reverse implication
  printf( "False reverse implication:\n" );
  printf( "0,0: %d\n", !( 0 || !0 ) );
  printf( "0,1: %d\n", !( 0 || !1 ) );
  printf( "1,0: %d\n", !( 1 || !0 ) );
  printf( "1,1: %d\n", !( 1 || !1 ) );
}
