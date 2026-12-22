#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#define line printf("----------\n");
typedef uint8_t u8;
u8 * 
full_adder (
        u8 a
        , u8 b
        , u8 cin
        ) {
    u8 *ret_arr = (u8*)malloc(2);
    ret_arr[0] = a ^ b ^ cin;
    ret_arr[1] = ( a & b ) | ( cin & ( a | b ) );
    return ret_arr;
}

u8 *
semi_adder ( u8 a, u8 b ) {
    u8 *ret_arr = (u8*)malloc(2);
    ret_arr[0] = a & b;
    ret_arr[1] = a | b;
    return ret_arr;
}
int
main ( void ) {
    /* Semi-adder */

    printf ( "Semi-Adder table: \n" );
    line;
    printf ( "A B | S C\n" );
    
    for ( u8 i = 0; i<2;i++ ) 
        for ( u8 j = 0; j<2; j++ ) {
                u8 *arr = semi_adder ( i, j );
                printf( "%d %d | %d %d\n", i, j, arr[0], arr[1] );
                free ( arr );
            }

    /* Full adder */

    printf ( "Full adder table: \n" );
    line;
    printf ( "A B Cin | S Cout\n" );
    for ( u8 i = 0; i<2; i++ ) 
        for ( u8 j = 0; j<2; j++ )
            for ( u8 k  = 0; k<2;k++ ) {
        u8 *arr = full_adder ( i, j, k ); 
        printf ( "%u %u %u   | %u %u\n", i, j, k, arr[0], arr[1] );
        free ( arr );
    }

    u8 a[] = { 1,0,1 };
    u8 b[] = { 0,0,1 };
    u8 result[5];
    int res_c = 0;
    int i = 2;
    u8 carry = 0;
    while ( i != -1 ) {
        u8 *arr = full_adder( a[i], b[i], carry );
        carry = arr[1];
        result[ res_c++ ] = arr[0];
        free ( arr );
        --i;
    }
    
    printf( "Full adder addiction example:\n" );
    printf( "101 + 001 result: " );
    for ( int j = res_c - 1; j >= 0; j-- ) printf( "%d", result[j] );
    return 0;
}
