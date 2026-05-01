CC      = gcc
CFLAGS  = -Wall -fPIC
AR      = ar

# ─── Phony targets ────────────────────────────────────────────────────────────
.PHONY: all run clean

# ─── Default: build everything ────────────────────────────────────────────────
all: program libinterpose_load.so

# ══════════════════════════════════════════════════════════════════════════════
# Object files
# ══════════════════════════════════════════════════════════════════════════════
fred.o: fred.c
	$(CC) $(CFLAGS) -c fred.c

john.o: john.c
	$(CC) $(CFLAGS) -c john.c

bill.o: bill.c
	$(CC) $(CFLAGS) -c bill.c

sam.o: sam.c
	$(CC) $(CFLAGS) -c sam.c

interpose_link.o: interpose_link.c
	$(CC) $(CFLAGS) -c interpose_link.c

interpose_load.o: interpose_load.c
	$(CC) $(CFLAGS) -c interpose_load.c

# ══════════════════════════════════════════════════════════════════════════════
# Static library  →  fred + john  (link-time interpositioning targets)
# ══════════════════════════════════════════════════════════════════════════════
libstatic.a: fred.o john.o
	$(AR) crv libstatic.a fred.o john.o

# ══════════════════════════════════════════════════════════════════════════════
# Shared library  →  bill + sam  (load-time interpositioning targets)
# ══════════════════════════════════════════════════════════════════════════════
libshared.so: bill.o sam.o
	$(CC) -shared -o libshared.so bill.o sam.o -lm

# ══════════════════════════════════════════════════════════════════════════════
# LD_PRELOAD library  →  load-time wrappers for bill and sam
# ══════════════════════════════════════════════════════════════════════════════
libinterpose_load.so: interpose_load.o
	$(CC) -shared -o libinterpose_load.so interpose_load.o -ldl

# ══════════════════════════════════════════════════════════════════════════════
# Main executable
#   -Wl,--wrap=fred  -Wl,--wrap=john  →  link-time interpositioning
#   interpose_link.o provides __wrap_fred / __wrap_john
# ══════════════════════════════════════════════════════════════════════════════
program: program.c interpose_link.o libstatic.a libshared.so
	$(CC) -Wall -o program program.c interpose_link.o \
	    -L. -lstatic -lshared -lm \
	    -Wl,--wrap=fred -Wl,--wrap=john

# ══════════════════════════════════════════════════════════════════════════════
# Run: activate load-time interpositioning via LD_PRELOAD
# ══════════════════════════════════════════════════════════════════════════════
run: all
	LD_LIBRARY_PATH=. LD_PRELOAD=./libinterpose_load.so ./program

# ══════════════════════════════════════════════════════════════════════════════
# Clean
# ══════════════════════════════════════════════════════════════════════════════
clean:
	rm -f *.o *.a *.so program
