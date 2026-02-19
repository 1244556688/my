# ----------------------------------------------------------------------
# MyOS Makefile
# ----------------------------------------------------------------------

# --- 工具鏈設定 ---
# 如果你有安裝交叉編譯器，請取消註解第一行
# CC = i686-elf-gcc
# AS = i686-elf-as
# 如果沒有，使用標準 GCC 加上 -m32 參數 (Linux 環境通常需要安裝 gcc-multilib)
CC = gcc
AS = as

# --- 編譯參數 ---
# -ffreestanding: 告訴編譯器沒有標準函式庫 (libc)
# -m32: 強制生成 32-bit 程式碼
# -g: 產生除錯資訊
CFLAGS = -std=gnu99 -ffreestanding -O2 -Wall -Wextra -m32 -g

# --- 連結參數 ---
# -nostdlib: 不連結標準啟動檔
# -lgcc: 連結 libgcc 以處理底層數學運算 (如 64-bit 除法)
LDFLAGS = -ffreestanding -O2 -nostdlib -m32 -T linker.ld

# --- 來源檔案與目標檔案 ---
# 這裡列出你提到的所有物件檔
OBJS = boot.o kernel.o graphics.o mouse.o

# 最終輸出的核心檔案名稱
KERNEL_BIN = myos.bin
# 最終輸出的 ISO 名稱
ISO_IMAGE = myos.iso

# ----------------------------------------------------------------------
# 規則區
# ----------------------------------------------------------------------

.PHONY: all clean iso run

all: $(ISO_IMAGE)

# 連結步驟：將所有 .o 檔連結成 myos.bin
$(KERNEL_BIN): $(OBJS) linker.ld
	@echo "Linking kernel..."
	$(CC) $(LDFLAGS) -o $@ $(OBJS) -lgcc
	@echo "Kernel built successfully: $@"

# 如果你有 .c 原始碼，這個規則會自動編譯它們
%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

# 如果你有 .s 組合語言原始碼 (假設使用 GAS 語法)
%.o: %.s
	$(AS) --32 -o $@ $<

# 打包 ISO 步驟 (使用 grub-mkrescue)
$(ISO_IMAGE): $(KERNEL_BIN) grub.cfg
	@echo "Creating ISO image..."
	# 1. 建立目錄結構
	mkdir -p isodir/boot/grub
	# 2. 複製核心檔案
	cp $(KERNEL_BIN) isodir/boot/
	# 3. 複製 GRUB 設定檔
	cp grub.cfg isodir/boot/grub/
	# 4. 生成 ISO (需要安裝 grub-common 和 xorriso)
	grub-mkrescue -o $(ISO_IMAGE) isodir
	@echo "ISO generated: $(ISO_IMAGE)"

# 清理編譯產生的檔案
clean:
	rm -rf *.o $(KERNEL_BIN) $(ISO_IMAGE) isodir

# 使用 QEMU 快速測試
run: $(ISO_IMAGE)
	qemu-system-i386 -cdrom $(ISO_IMAGE)
