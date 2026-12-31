# Part of LibXtract
#
# SPDX-FileCopyrightText: 2026 Jamie Bullock
# SPDX-License-Identifier: Zlib

# Bounded model checking of the feature functions with CBMC. The library and
# the harnesses are compiled once into a goto binary; every function named
# verify_* in it is a proof, run as a separate CBMC invocation so that `make
# -j` runs them in parallel. A proof covers every input vector of length 0 to
# VERIFY_MAX_N, every argv value and a missing argv, and reports any out of
# bounds access, invalid pointer, pointer formed outside its object, integer
# division by zero, signed overflow, conversion to a type that cannot hold the
# value, or loop that the bound cannot unwind. NaN and infinity are valid inputs and
# are not checked for. The portable code path is checked on every host, with
# __APPLE__ undefined; the transform is replaced by a stub that fills the
# buffer with arbitrary values, so the transform-based proofs cover the
# library's handling of any transform output and say nothing about the
# transform.
# math_stub.c does the same for remainder, which the SMT backend cannot
# encode, for pow, whose CBMC model needs it, for cbrt, atan2, frexp and
# ldexp, which CBMC has no model of, and for fma, whose model fails a proof at
# the product of 0 and infinity: each returns any value, and frexp writes any
# exponent that a finite value has.
# The library's sort is proved once, in verify_sort.c, which compiles it under
# another name. The proofs of the functions that call it take sort_stub.c in
# its place, which fills the buffer with arbitrary values, so that the cost of
# the sort is not paid again in each of them.
# The mean in two parts is proved the same way, in verify_mean.c. It tests a
# sum of doubles, which formula slicing cannot drop, and mean_stub.c returns
# any two values for a series that it checks has an element and can be read.
# The centroid of a spectrum in two parts is proved the same way, in
# verify_centroid.c, with the sums behind it and behind the spectral moments.
# Each tests sums of doubles, and centroid_stub.c returns any values for a
# spectrum that it checks can be read.
# The sums of powers, their roots and the geometric mean are proved the same
# way, in verify_power_sum.c. A sum of powers is taken again over its largest
# or smallest magnitude when a test of the sum fails, and the geometric mean
# converts a sum of exponents to an int, and power_sum_stub.c returns any
# values for a series that it checks can be read.
# The context is proved the same way, in verify_context.c. In context_stub.c
# a take of scratch is an allocation of exactly the size asked for, which may
# fail, so that a proof reports a function that writes one element past what
# it took, and covers the context refusing.
# The library is compiled with sqrt renamed to stub_sqrt, which math_stub.c
# defines. It calls sqrt unless a harness sets stub_any_sqrt, and then it
# returns any value. CBMC models sqrt with assumptions on two products of
# doubles, which formula slicing cannot drop, and a proof that takes a
# spectrum pays for them once per bin and unwinding. A harness sets the flag
# only for code whose array indexes and loop bounds are valid for every value
# a square root returns.
# Requires cbmc, goto-cc and goto-instrument, and bitwuzla on the PATH.
CBMC ?= cbmc
GOTO_CC ?= goto-cc
GOTO_INSTRUMENT ?= goto-instrument
VERIFY_MAX_N ?= 32
# The proofs in SMALL_PROOFS run at this input bound, and each such harness
# draws its N from nondet_small_length(). Formula slicing cannot drop a
# floating-point value that a branch tests (a loudness total, a filter's log
# floor, a band's zero amplitude, the comparisons that order a moving
# extremum's deque or an ordinal pattern, the threshold test on every
# element of a Lempel-Ziv phrase, the tolerance test on every pair of
# elements that sample and approximate entropy compare, the sign of every
# lag of the NSDF behind mcleod_f0, periodicity and signal_confidence, the
# band edge test on every bin frequency in spectral_contrast and
# spectral_valleys, the range test
# and pitch class of every bin frequency in chroma), and the
# solver's cost in those values grows too fast for VERIFY_MAX_N to be
# reachable. covariance_matrix is here for its loops: one over the elements
# of a series inside two over the series, whose unwindings multiply.
VERIFY_SMALL_N ?= 8
SMALL_PROOFS = verify_hps verify_mcleod_f0 verify_wavelet_f0 verify_sharpness \
	verify_tristimulus_1 verify_tristimulus_2 verify_tristimulus_3 \
	verify_filterbank_energies verify_log_filterbank_energies verify_filterbank_cepstrum \
	verify_filterbank_entropies verify_spectral_subband_centroids \
	verify_moving_max verify_moving_min verify_permutation_entropy \
	verify_lempel_ziv_complexity verify_sample_entropy verify_approximate_entropy \
	verify_periodicity verify_signal_confidence verify_spectral_contrast \
	verify_spectral_valleys verify_chroma verify_covariance_matrix
# The filterbank proofs take a filterbank of up to this many filters, at least
# 1; the count multiplies the formula, and N is the bound the proofs are about.
VERIFY_MAX_FILTERS ?= 2
# principal_variances is built with this sweep limit in place of its own.
# Every sweep makes the same accesses to a matrix of arbitrary values, so the
# count multiplies the formula without bearing on what the proof checks.
VERIFY_MAX_SWEEPS ?= 2

GOTO_BINARY = xtract.gb
PROOF_DIR = .proofs

SORT_SRC := ../src/sort.c
MEAN_SRC := ../src/mean.c
CENTROID_SRC := ../src/centroid.c
CONTEXT_SRC := ../src/context.c
POWER_SUM_SRC := ../src/power_sum.c
LIB_SRC := $(filter-out ../src/ooura/fftsg.c $(SORT_SRC) $(MEAN_SRC) $(CENTROID_SRC) $(CONTEXT_SRC) $(POWER_SUM_SRC), \
	$(wildcard ../src/*.c ../src/ooura/*.c ../src/c-ringbuf/*.c))
HARNESS_SRC := $(wildcard verify_*.c) centroid_stub.c context_stub.c fft_stub.c math_stub.c mean_stub.c power_sum_stub.c \
	sort_stub.c
HEADERS := verify.h $(wildcard ../include/xtract/*.h ../src/*.h ../src/ooura/*.h \
	../src/c-ringbuf/*.h)

# goto-cc reports a call to a function that nothing declares as a warning,
# which -Wall prints and -Werror makes an error.
CFLAGS = -Wall -Werror -U__APPLE__ $(if $(VERIFY_ANY_LENGTH),-DVERIFY_ANY_LENGTH) -DVERIFY_MAX_N=$(VERIFY_MAX_N) -DVERIFY_SMALL_N=$(VERIFY_SMALL_N) \
	-DVERIFY_MAX_FILTERS=$(VERIFY_MAX_FILTERS) -DXTRACT_JACOBI_MAX_SWEEPS=$(VERIFY_MAX_SWEEPS) \
	-Dsqrt=stub_sqrt -std=c99 -I../include -I../src

# Every loop may run once per input element, and the bark band loop runs
# XTRACT_BARK_BANDS times whatever N is, so the bound is the larger of the two
# plus one for the exit check.
UNWIND := $(shell expr $(VERIFY_MAX_N) + 1)
ifeq ($(shell test $(UNWIND) -lt 27 && echo low), low)
    UNWIND := 27
endif
# No proof in SMALL_PROOFS reaches the bark band loop, and the unwinding
# depth multiplies the formula for every nested loop, so the small bound
# unwinds only as far as its N requires.
SMALL_UNWIND := $(shell expr $(VERIFY_SMALL_N) + 1)
$(addprefix $(PROOF_DIR)/, $(addsuffix .proved, $(SMALL_PROOFS))): UNWIND = $(SMALL_UNWIND)
# chroma's loops over the result run XTRACT_PITCH_CLASSES times whatever N is.
$(PROOF_DIR)/verify_chroma.proved: UNWIND = $(shell expr $(VERIFY_SMALL_N) + 1 + 12)
# principal_variances takes a matrix of up to three rows, and its sweep loop
# runs VERIFY_MAX_SWEEPS times.
$(PROOF_DIR)/verify_principal_variances.proved: UNWIND = $(shell expr $(VERIFY_MAX_SWEEPS) + 2)
# A context of any size doubles its transform length from 2 to the power of two
# at or above XTRACT_MAX_LENGTH, which is 2^59 on a 64-bit host: 58 times.
$(PROOF_DIR)/verify_context_of_any_size.proved: UNWIND = 59
# coherence takes up to twelve elements, the bound its harness sets.
$(PROOF_DIR)/verify_coherence.proved: UNWIND = 13
# welch_spectrum takes up to eight elements, the bound its harness sets.
$(PROOF_DIR)/verify_welch_spectrum.proved: UNWIND = 9
# cooccurrence_matrix takes six elements in one proof and up to four in the
# other, the bounds its harnesses set.
$(PROOF_DIR)/verify_cooccurrence_matrix.proved: UNWIND = 7
$(PROOF_DIR)/verify_cooccurrence_matrix_of_any_width.proved: UNWIND = 5
# local_binary_patterns takes up to twelve elements in one proof and eight in
# the other, and compares each with its eight neighbours, then fills ten
# classes.
$(PROOF_DIR)/verify_local_binary_patterns.proved: UNWIND = 11
$(PROOF_DIR)/verify_local_binary_patterns_of_any_width.proved: UNWIND = 11
# The sort's sift loop descends one level of the heap for each time round, so
# it runs at most log2(VERIFY_MAX_N) times, and the sort calls it once for
# every value. Unwound to the general bound, its copies are most of the
# formula.
SIFT_UNWIND := $(shell n=$(VERIFY_MAX_N); u=1; while [ $$n -gt 1 ]; do n=$$((n / 2)); u=$$((u + 1)); done; echo $$u)
$(PROOF_DIR)/verify_sort_ascending.proved: CBMC_FLAGS += --unwindset sift_down.0:$(SIFT_UNWIND)

# The feature functions are floating-point loops, and the solver cost is in
# the doubles. Formula slicing drops the arithmetic that no property depends
# on, and Bitwuzla decides what remains in a fraction of the time and memory
# of the built-in SAT solver. CBMC_SOLVER= (empty) uses the built-in solver.
CBMC_SOLVER ?= --bitwuzla
UNWINDING_ASSERTIONS ?= --unwinding-assertions
CBMC_FLAGS = --unwind $(UNWIND) $(UNWINDING_ASSERTIONS) --slice-formula $(CBMC_SOLVER) \
	--bounds-check --pointer-check --div-by-zero-check --signed-overflow-check \
	--pointer-overflow-check --conversion-check --malloc-may-fail --malloc-fail-null --drop-unused-functions

# The stamps hold the flags and the source list each product was made with, so
# that a changed bound, solver or source set rebuilds the binary or reruns the
# proofs.
CFLAGS_STAMP = $(PROOF_DIR)/cflags
CBMC_FLAGS_STAMP = $(PROOF_DIR)/cbmc_flags
HARNESS_LIST = $(PROOF_DIR)/harnesses

all: $(HARNESS_LIST)
	@$(MAKE) proofs HARNESSES="$$(tr '\n' ' ' < $(HARNESS_LIST))"

$(CFLAGS_STAMP): force
	@mkdir -p $(PROOF_DIR)
	@echo '$(CFLAGS) $(LIB_SRC) $(HARNESS_SRC)' > $@.new
	@if cmp -s $@ $@.new; then $(RM) $@.new; else mv $@.new $@; fi

$(CBMC_FLAGS_STAMP): force
	@mkdir -p $(PROOF_DIR)
	@echo '$(UNWIND) $(SMALL_UNWIND) $(CBMC_FLAGS)' > $@.new
	@if cmp -s $@ $@.new; then $(RM) $@.new; else mv $@.new $@; fi

# goto-cc links a call to a declared function that has no body without a
# message, and each proof that reaches the call then fails when it runs.
# The build fails here if the binary calls such a function that this tree
# declares. The symbol table gives a file of this tree by its relative path
# and a system header by its full path. CBMC gives a function named nondet_
# any value, and the harnesses declare theirs without a body.
$(GOTO_BINARY): $(LIB_SRC) $(SORT_SRC) $(MEAN_SRC) $(CENTROID_SRC) $(CONTEXT_SRC) $(POWER_SUM_SRC) $(HARNESS_SRC) $(HEADERS) \
		$(CFLAGS_STAMP)
	$(GOTO_CC) $(CFLAGS) -o $@ $(LIB_SRC) $(HARNESS_SRC)
	@$(GOTO_INSTRUMENT) --show-symbol-table $@ > $(PROOF_DIR)/symbols
	@awk '/^Symbol\.+: / { name = $$2 } /^Location\.+: file [^\/<]/ { print name }' \
		$(PROOF_DIR)/symbols > $(PROOF_DIR)/declared
	@$(GOTO_INSTRUMENT) --list-undefined-functions $@ > $(PROOF_DIR)/undefined
	@if grep -v '^nondet_' $(PROOF_DIR)/undefined | grep -x -F -f $(PROOF_DIR)/declared; then \
		echo "$@ calls the functions above, which have no body"; exit 1; \
	fi

$(HARNESS_LIST): $(GOTO_BINARY)
	@$(GOTO_INSTRUMENT) --list-goto-functions $(GOTO_BINARY) > $@.functions
	@awk '/^verify_/ { print $$1 }' $@.functions > $@
	@test -s $@ || { echo "no verify_ function in $(GOTO_BINARY)"; $(RM) $@; exit 1; }

proofs: $(addprefix $(PROOF_DIR)/, $(addsuffix .proved, $(HARNESSES)))
	@test -n "$(HARNESSES)" || { echo "no harness given"; exit 1; }
	@echo "$(words $(HARNESSES)) proofs passed"

$(PROOF_DIR)/%.proved: $(GOTO_BINARY) $(CBMC_FLAGS_STAMP)
	@mkdir -p $(PROOF_DIR)
	@if $(CBMC) $(GOTO_BINARY) --function $* $(CBMC_FLAGS) > $(PROOF_DIR)/$*.log 2>&1; then \
		echo "$*: proved"; touch $@; \
	else \
		echo "$*: FAILED (verify/$(PROOF_DIR)/$*.log)"; \
		grep -E "FAILURE|unwinding assertion|^\*\*" $(PROOF_DIR)/$*.log | head -20; \
		exit 1; \
	fi

# The proofs again with VERIFY_ANY_LENGTH, in a binary and a proof directory
# of their own: a harness's length is any value up to XTRACT_MAX_LENGTH,
# negative lengths included. Every loop is cut after ANY_LENGTH_UNWIND
# iterations with no unwinding assertion, so these check the argument checks,
# the size arithmetic and the first iterations of each loop at every length,
# and the bounded proofs above check the loops whole. CBMC does not make an
# object above 2^56 bytes, so a length of more than 2^53 elements is not
# reached.
ANY_LENGTH_UNWIND ?= 3
ANY_LENGTH = $(MAKE) GOTO_BINARY=xtract_any_length.gb PROOF_DIR=.proofs-any-length VERIFY_ANY_LENGTH=1 \
	UNWIND=$(ANY_LENGTH_UNWIND) SMALL_UNWIND=$(ANY_LENGTH_UNWIND) UNWINDING_ASSERTIONS=--no-unwinding-assertions

any-length:
	@$(ANY_LENGTH) all

any-length-binary:
	@$(ANY_LENGTH) xtract_any_length.gb

clean:
	@$(RM) -r $(GOTO_BINARY) $(PROOF_DIR) xtract_any_length.gb .proofs-any-length

# goto-cc writes the binary before -Werror fails the build, and a binary left
# in place would be taken for a good one by the next run.
.DELETE_ON_ERROR:

.PHONY: all proofs any-length any-length-binary clean force
