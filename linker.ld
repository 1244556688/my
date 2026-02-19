/* 定義進入點，這必須與你的 boot.o 中的標籤一致 (通常是 _start) */
ENTRY(_start)

SECTIONS
{
	/* 核心起始位置設為 1MB */
	. = 1M;

	/* Multiboot Header 必須要在最前面 (通常在 .text 的前 8KB 內) */
	.text BLOCK(4K) : ALIGN(4K)
	{
		*(.multiboot)
		*(.text)
	}

	/* Read-only data */
	.rodata BLOCK(4K) : ALIGN(4K)
	{
		*(.rodata)
	}

	/* Read-write data (initialized) */
	.data BLOCK(4K) : ALIGN(4K)
	{
		*(.data)
	}

	/* Read-write data (uninitialized) and stack */
	.bss BLOCK(4K) : ALIGN(4K)
	{
		*(COMMON)
		*(.bss)
	}
}

