# Homework 09 - Overflow Interrupt

Rewrite the INTO (INT 4) overflow interrupt service routine to report signed overflow.

## Tasks

1. Save the old INT 4 vector and install a new interrupt service routine that reports the overflow.
2. Test both cases: an operation that sets OF (INTO fires) and one that does not (INTO falls through), without using JO or JNO.
3. Use C with inline assembly to report the overflow and avoid C's undefined behavior on signed overflow.
4. Analyze how divide-by-zero and overflow are handled at the hardware, operating-system, and language levels.
