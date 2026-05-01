/*
 * Link-time interpositioning for fred() and john().
 *
 * When the program is linked with -Wl,--wrap=fred -Wl,--wrap=john:
 *   - Every call to fred()  is redirected to __wrap_fred()
 *   - Every call to john()  is redirected to __wrap_john()
 *   - __real_fred() / __real_john() reach the original implementations
 *     in libstatic.a
 */

#include <stdio.h>

/* Declarations of the real functions (resolved by the linker) */
void __real_fred(int arg);
void __real_john(double arg);

void __wrap_fred(int arg)
{
    printf("[link-time interpose] fred is called\n");
    __real_fred(arg);   /* call the original implementation */
}

void __wrap_john(double arg)
{
    printf("[link-time interpose] john is called\n");
    __real_john(arg);   /* call the original implementation */
}
