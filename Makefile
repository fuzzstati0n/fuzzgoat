CC=afl-clang-fast
DEPS=main.c fuzzgoat.c
CFLAGS=-I. -g
LIBS=-lm
ASAN=-fsanitize=address

# Targets
all: fuzzgoat fuzzgoat_ASAN

fuzzgoat: $(DEPS)
	$(CC) -o fuzzgoat $(CFLAGS) $^ $(LIBS)

fuzzgoat_ASAN: $(DEPS)
	$(CC) $(ASAN) -o fuzzgoat_ASAN $(CFLAGS) $^ $(LIBS)

# Default AFL Fuzzing
afl: fuzzgoat
	afl-fuzz -i in -o out -- ./fuzzgoat @@

# Fuzzing with Threadsafe Counters
afl_threadsafety: fuzzgoat
	AFL_LLVM_THREADSAFE_INST=1 afl-fuzz -i in -o out_threadsafety -- ./fuzzgoat @@

# Fuzzing with NeverZero Feature
afl_neverzero: fuzzgoat
	AFL_LLVM_LAF_TRANSFORM=NEVERZERO afl-fuzz -i in -o out_neverzero -- ./fuzzgoat @@

# Fuzzing in Persistent Mode
afl_persistent: fuzzgoat
	AFL_PERSISTENT=1 afl-fuzz -i in -o out_persistent -- ./fuzzgoat @@

# Cleaning Up
.PHONY: clean
clean:
	rm -f ./fuzzgoat ./fuzzgoat_ASAN
	rm -rf out out_threadsafety out_neverzero out_persistent
