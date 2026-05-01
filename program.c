#include <stdlib.h>
#include "lib.h"

int main()
{
    /* fred and john are from the static library (libstatic.a).
       They are intercepted at link time via --wrap.            */
    fred(42);
    john(2.0);

    /* bill and sam are from the shared library (libshared.so).
       They are intercepted at load time via LD_PRELOAD.        */
    bill("Hello World!");
    sam(3.14159265358979);

    exit(0);
}
