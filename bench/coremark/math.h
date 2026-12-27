#ifndef _MATH_H
#define _MATH_H

/* Minimal baremetal math.h for CoreMark's cvt.c.
 * HAS_FLOAT=0 in this port, so none of these are executed; they exist
 * only to satisfy cvt.c's compilation. */

static inline double fabs(double x) { return x < 0 ? -x : x; }
static inline double floor(double x) {
    long i = (long)x;
    if (x < 0 && (double)i != x) i--;
    return (double)i;
}
static inline double modf(double x, double *iptr) {
    long i = (long)x;
    *iptr = (double)i;
    return x - (double)i;
}
static inline double fmod(double x, double y) {
    if (y == 0.0) return 0.0;
    long q = (long)(x / y);
    return x - (double)q * y;
}

#endif
