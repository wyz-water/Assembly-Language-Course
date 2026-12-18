/* ovf9.c : solve overflow reporting in C with inline assembly.
 * The overflow check is done by the INTO instruction itself
 * (no JO/JNO logic): when OF=1, INTO raises the #OF exception
 * (INT 4), and the unhandled-exception filter reports it.
 * This avoids relying on C's undefined behavior for signed
 * overflow.
 */
#include <stdio.h>
#include <windows.h>

static LONG WINAPI overflow_filter(EXCEPTION_POINTERS *ep)
{
    if (ep->ExceptionRecord->ExceptionCode == EXCEPTION_INT_OVERFLOW) {
        printf("overflow detected by #OF exception (INT 4 / INTO)\n");
        ExitProcess(1);
    }
    return EXCEPTION_CONTINUE_SEARCH;
}

int main(void)
{
    SetUnhandledExceptionFilter(overflow_filter);

    /* case 1: 1+1, OF stays 0, INTO falls through */
    __asm__ volatile ("movb $1, %%al\n\t"
                      "addb $1, %%al\n\t"
                      "into\n\t"
                      ::: "eax", "cc");
    printf("no overflow, INTO did nothing\n");

    /* case 2: 127+1, OF becomes 1, INTO raises the exception */
    __asm__ volatile ("movb $127, %%al\n\t"
                      "addb $1, %%al\n\t"
                      "into\n\t"
                      ::: "eax", "cc");
    printf("this line should not be printed\n");
    return 0;
}