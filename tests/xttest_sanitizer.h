/* Part of LibXtract
 *
 * SPDX-FileCopyrightText: 2026 Jamie Bullock
 * SPDX-License-Identifier: Zlib
 */

#ifndef XTTEST_SANITIZER_H
#define XTTEST_SANITIZER_H

#if defined(__SANITIZE_ADDRESS__)
#define XTTEST_ADDRESS_SANITIZER
#elif defined(__has_feature)
#if __has_feature(address_sanitizer)
#define XTTEST_ADDRESS_SANITIZER
#endif
#endif

#endif
