/*
 * Copyright (c) 2015-2019 Contributors as noted in the AUTHORS file
 *
 * This file is part of Solo5, a sandboxed execution environment.
 *
 * Permission to use, copy, modify, and/or distribute this software
 * for any purpose with or without fee is hereby granted, provided
 * that the above copyright notice and this permission notice appear
 * in all copies.
 *
 * THE SOFTWARE IS PROVIDED "AS IS" AND THE AUTHOR DISCLAIMS ALL
 * WARRANTIES WITH REGARD TO THIS SOFTWARE INCLUDING ALL IMPLIED
 * WARRANTIES OF MERCHANTABILITY AND FITNESS. IN NO EVENT SHALL THE
 * AUTHOR BE LIABLE FOR ANY SPECIAL, DIRECT, INDIRECT, OR
 * CONSEQUENTIAL DAMAGES OR ANY DAMAGES WHATSOEVER RESULTING FROM LOSS
 * OF USE, DATA OR PROFITS, WHETHER IN AN ACTION OF CONTRACT,
 * NEGLIGENCE OR OTHER TORTIOUS ACTION, ARISING OUT OF OR IN
 * CONNECTION WITH THE USE OR PERFORMANCE OF THIS SOFTWARE.
 */

#include "solo5.h"
#include "../../bindings/lib.c"

static void puts(const char *s)
{
    solo5_console_write(s, strlen(s));
}

int solo5_app_main(const struct solo5_start_info *si __attribute__((unused)))
{
    puts("\n**** Solo5 standalone test_fpu_pe ****\n\n");

    /* Marking the variables as volatile should avoid constant-folding. */
    volatile float a, b;
    float result, diff;

    /*
     * 1.0 / 10.0 can't be precisely represented on x86/x64 and sets the
     * PE (Precision Exception) flag in MXCSR. This could lead to a XM trap
     * if the MXCSR PM (Precision Mask) bit is not set. See issue #736.
     */
    a = 1.0;
    b = 10.0;

    result = a / b;

    /*
     * The point of this test is not to check if the result is 0.1, but
     * rather whether of not the XM trap is raised. Still, try to check
     * the result, to make sure that the compiler does not optimize out
     * things.
     */
    diff = result - 0.1;
    if (diff < 0.0)
        diff = -diff;

    if (diff < 0.001)
        puts("SUCCESS\n");
    else
        return SOLO5_EXIT_FAILURE;

    return SOLO5_EXIT_SUCCESS;
}
