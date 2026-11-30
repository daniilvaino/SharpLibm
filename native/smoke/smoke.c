/* Compiles against sharplibm.h and links against the library, alongside
   <math.h>; CI builds and runs it on Linux:

     cc -o smoke native/smoke/smoke.c -I<publish> <publish>/sharplibm.so
*/
#include <math.h>
#include <stdio.h>
#include "sharplibm.h"

int main(void)
{
    int failures = 0;
    double s, c;
    sincos(0.5, &s, &c);
    failures += fmod(7.5, 2) != 1.5;
    failures += pow(2, 10) != 1024;
    failures += s * s + c * c < 0.9999999999999998 || s * s + c * c > 1.0000000000000002;
    failures += llround(-2.5) != -3;
    failures += erfinv(0) != 0;
    printf("sin(0.5) = %.17g, cos(0.5) = %.17g, %d failure(s)\n", s, c, failures);
    return failures;
}
