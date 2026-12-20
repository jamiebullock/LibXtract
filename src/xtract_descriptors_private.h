/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTRACT_DESCRIPTORS_PRIVATE_H
#define XTRACT_DESCRIPTORS_PRIVATE_H

#include "xtract/libxtract.h"

extern const xtract_function_descriptor_t xtract_descriptor_table[XTRACT_FEATURES];

void *xtract_build_init_mel_filterbank(const double *parameters);
void xtract_release_init_mel_filterbank(void *object);
void *xtract_build_init_gammatone_filterbank(const double *parameters);
void xtract_release_init_gammatone_filterbank(void *object);
void *xtract_build_init_bark(const double *parameters);
void xtract_release_init_bark(void *object);
void *xtract_build_init_window(const double *parameters);
void xtract_release_init_window(void *object);
void *xtract_build_init_dct(const double *parameters);
void xtract_release_init_dct(void *object);
void *xtract_build_init_cqt(const double *parameters);
void xtract_release_init_cqt(void *object);
void *xtract_build_last_n_state_new(const double *parameters);
void xtract_release_last_n_state_new(void *object);

/* The functions an expression for a length can call, as the generated
 * xtract_length_is_accepted() and xtract_result_length() do. The root of a
 * number that is not a perfect square is 0. */
int xtract_rule_is_power_of_two(const long long n);
int xtract_rule_is_square(const long long n);
long long xtract_rule_root(const long long n);
long long xtract_rule_filter_count(const void *filterbank);
long long xtract_rule_filterbank_size(const void *filterbank);
long long xtract_rule_band_count(const void *kernel);
long long xtract_rule_kernel_size(const void *kernel);
long long xtract_rule_window_length(const void *window);
long long xtract_rule_capacity(const void *state);

/* Whether an argument that a rule reads lies in its range, which for an
 * argument of type XTRACT_FLOAT also needs it to be a whole number. A rule
 * tests each whole argument it reads this way before its arithmetic */
int xtract_rule_is_in(const long long value, const long long min, const long long max);
int xtract_rule_is_whole_in(const double value, const long long min, const long long max);

#endif
