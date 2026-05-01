/*
 * Load-time interpositioning for bill() and sam().
 *
 * This file is compiled into a shared library (libinterpose_load.so).
 * When the program is run with:
 *   LD_PRELOAD=./libinterpose_load.so ./program
 * the dynamic linker loads this library first, so calls to bill() and
 * sam() are caught here.  dlsym(RTLD_NEXT, ...) is used to find the
 * original implementations in libshared.so.
 */

#define _GNU_SOURCE
#include <stdio.h>
#include <dlfcn.h>

void bill(char *arg)
{
    printf("[load-time interpose] bill is called\n");

    /* Look up the next 'bill' in the dynamic linker search order */
    void (*orig_bill)(char *) = dlsym(RTLD_NEXT, "bill");
    orig_bill(arg);     /* call the original implementation */
}

void sam(double arg)
{
    printf("[load-time interpose] sam is called\n");

    /* Look up the next 'sam' in the dynamic linker search order */
    void (*orig_sam)(double) = dlsym(RTLD_NEXT, "sam");
    orig_sam(arg);      /* call the original implementation */
}
