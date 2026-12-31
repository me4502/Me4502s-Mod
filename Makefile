SOURCES := src/*.c src/elements/*.c src/graphics/*.c
CFLAGS := -w -std=c99 -fcommon -D_POSIX_C_SOURCE=200112L -Iincludes/ -DLUACONSOLE
OFLAGS := -O3 -ffast-math -ftree-vectorize -funsafe-math-optimizations
LFLAGS := -lpthread -lX11 -lSDL -lfftw3f -lm -lbz2 -llua5.1
LFLAGS_X := -lm -lbz2 -lSDLmain -I/Library/Frameworks/Python.framework/Versions/$(PY_VERSION)/include/python$(PY_VERSION)
LFLAGS_WIN ?= -lmingw32 -Wl,-Bstatic -lgnurx -ltre -lintl -liconv -lcharset -Wl,-Bdynamic -lws2_32 -lSDLmain -lpthread -lSDL -Wl,-Bstatic -lfftw3f -Wl,-Bdynamic -lm -Wl,-Bstatic -lbz2 -Wl,-Bdynamic -llua5.1
MFLAGS_SSE3 := -march=native -DX86 -DX86_SSE3 -msse3
MFLAGS_SSE2 := -march=native -DX86 -DX86_SSE2 -msse2
MFLAGS_SSE := -march=native -DX86 -DX86_SSE
MFLAGS_SSE3_64 := -march=x86-64 -mtune=generic -DX86 -DX86_SSE3 -msse3
FLAGS_DBUG := -Wall -std=c99 -D_POSIX_C_SOURCE=200112L -pg -DX86 -DX86_SSE3 -msse3 -g
COMPILER := gcc
WIN_COMPILER := gcc
WIN_RES := windres
CC_WIN64 ?= x86_64-w64-mingw32-gcc
WIN64_RES ?= x86_64-w64-mingw32-windres
WIN64_STRIP ?= x86_64-w64-mingw32-strip
LINUX_TARG := powder-64-sse2 powder-sse powder-sse2
WIN32_TARG := powder-sse.exe powder-sse2.exe
WIN64_TARG := powder-64-sse3.exe

render: $(SOURCES)
	$(COMPILER) -m32 -o$@ $(CFLAGS) $(OFLAGS) $(LFLAGS) $(MFLAGS_SSE3) $(SOURCES) -DLIN32 -DRENDERER
	strip $@
	mv $@ build

render-x: $(SOURCES)
	$(COMPILER) -o $@ $(CFLAGS) $(OFLAGS) $(LFLAGS_X) -lSDL $(MFLAGS) $(SOURCES) -framework Cocoa -DMACOSX -DRENDERER -arch x86_64
	strip $@
	mv $@ build

powder: $(SOURCES)
	$(COMPILER) -DINTERNAL -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE3) $(SOURCES) $(LFLAGS) -DLIN64
	mv $@ build

powder-debug-64: $(SOURCES)
	$(COMPILER) -m64 -o$@ $(FLAGS_DBUG) -DLIN64 $(SOURCES) -Iincludes/ $(LFLAGS)
	mv $@ build

powder-debug: $(SOURCES)
	$(COMPILER) -DINTERNAL -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE3) $(SOURCES) $(LFLAGS) -DLIN64 $(FLAGS_DBUG)
	mv $@ build

powder-sse3: $(SOURCES)
	$(COMPILER) -m32 -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE3) $(SOURCES) $(LFLAGS) -DLIN32
	strip $@
	mv $@ build
powder-sse2: $(SOURCES)
	$(COMPILER) -m32 -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE2) $(SOURCES) $(LFLAGS) -DLIN32
	strip $@
	mv $@ build
powder-sse: $(SOURCES)
	$(COMPILER) -m32 -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE) $(SOURCES) $(LFLAGS) -DLIN32
	strip $@
	mv $@ build

powder-64-sse3-opengl: $(SOURCES)
	$(COMPILER) -m64 -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE3) $(SOURCES) $(LFLAGS) -DLIN64 -lGL -lGLU -DOpenGL
	strip $@
	mv $@ build
powder-64-sse3: $(SOURCES)
	$(COMPILER) -m64 -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE3_64) $(SOURCES) $(LFLAGS) -Wl,--disable-new-dtags -Wl,-rpath,'$$ORIGIN' -DLIN64
	strip $@
	mv $@ build
powder-64-sse2: $(SOURCES)
	$(COMPILER) -m64 -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE2) $(SOURCES) $(LFLAGS) -DLIN64
	strip $@
	mv $@ build

powder-icc: $(SOURCES)
	/opt/intel/Compiler/11.1/073/bin/intel64/icc -m64 -o$@ -Iincludes/ -O2 -march=core2 -msse3 -mfpmath=sse -lSDL -lbz2 -lm -xW $(SOURCES) -std=c99 -D_POSIX_C_SOURCE=200112L

powder-res.o: src/Resources/powder-res.rc src/Resources/powder.ico src/Resources/document.ico
	$(WIN_RES) src/Resources/powder-res.rc powder-res.o

powder-res-64.o: src/Resources/powder-res.rc src/Resources/powder.ico src/Resources/document.ico
	$(WIN64_RES) src/Resources/powder-res.rc powder-res-64.o

powder-sse3.exe: $(SOURCES) powder-res.o
	$(WIN_COMPILER) -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE3) $(SOURCES) powder-res.o -lmingw32 -lregex -lws2_32 -lSDLmain $(LFLAGS) -mwindows -DWIN32
	strip $@
	chmod 0644 $@
	mv $@ build

powder-sse2.exe: $(SOURCES) powder-res.o
	$(WIN_COMPILER) -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE2) $(SOURCES) powder-res.o -lmingw32 -lregex -lws2_32 -lSDLmain $(LFLAGS) -mwindows -DWIN32
	strip $@
	chmod 0644 $@
	mv $@ build

powder-sse.exe: $(SOURCES) powder-res.o
	$(WIN_COMPILER) -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE) $(SOURCES) powder-res.o -lmingw32 -lregex -lws2_32 -lSDLmain $(LFLAGS) -mwindows -DWIN32
	strip $@
	chmod 0644 $@
	mv $@ build

powder-64-sse3.exe: $(SOURCES) powder-res-64.o
	$(CC_WIN64) -m64 -o$@ $(CFLAGS) $(OFLAGS) $(MFLAGS_SSE3_64) -DWIN32 $(SOURCES) powder-res-64.o $(LFLAGS_WIN) -mwindows
	$(WIN64_STRIP) $@
	chmod 0644 $@
	mv $@ build

powder-x: $(SOURCES)
	gcc -o $@ $(CFLAGS) $(OFLAGS) $(LFLAGS_X) $(MFLAGS) $(SOURCES) -DMACOSX -DPIX32BGRA -arch x86_64 -framework Cocoa -framework SDL -framework Python
	strip $@ 
	mv $@ build/Powder.app/Contents/MacOS/
	./build/Powder.app/Contents/MacOS/powder-x

powder-x-ogl: $(SOURCES)
	gcc -o $@ $(CFLAGS) $(OFLAGS) $(LFLAGS_X) $(MFLAGS) $(SOURCES) -DOpenGL -DMACOSX -DPIX32BGRA -arch x86_64 -framework Cocoa -framework SDL -framework OpenGL -framework Python
	strip $@ 
	mv $@ build

# Apple Silicon macOS build. Keep the legacy x86_64 targets above unchanged.
MACOS_ARM64_CC ?= clang
MACOS_ARM64_SDL_PREFIX ?= $(shell brew --prefix sdl12-compat 2>/dev/null)
MACOS_ARM64_LUA_PREFIX ?= $(shell brew --prefix luajit 2>/dev/null)
MACOS_ARM64_FFTW_PREFIX ?= $(shell brew --prefix fftw 2>/dev/null)
MACOS_ARM64_CFLAGS := $(CFLAGS) -I$(MACOS_ARM64_SDL_PREFIX)/include -O3 -ffast-math -DMACOSX -DPIX32OGL -arch arm64
MACOS_ARM64_LDFLAGS := -L$(MACOS_ARM64_SDL_PREFIX)/lib -L$(MACOS_ARM64_LUA_PREFIX)/lib -L$(MACOS_ARM64_FFTW_PREFIX)/lib
MACOS_ARM64_LIBS := -lSDLmain -lSDL -lluajit-5.1 -lfftw3f -lbz2 -lm -pthread -framework Cocoa -framework ApplicationServices -framework CoreFoundation

.PHONY: powder-macos-arm64
powder-macos-arm64: build/powder-macos-arm64

build/powder-macos-arm64: Makefile $(SOURCES) $(wildcard includes/*.h includes/lua5.1/*.h)
	mkdir -p build
	$(MACOS_ARM64_CC) $(MACOS_ARM64_CFLAGS) $(SOURCES) $(MACOS_ARM64_LDFLAGS) $(MACOS_ARM64_LIBS) -o $@

MACOS_ARM64_APP := build/Me4502s Mod.app
MACOS_ARM64_CONTENTS := $(MACOS_ARM64_APP)/Contents

.PHONY: powder-macos-app
powder-macos-app: powder-macos-arm64
	rm -rf "$(MACOS_ARM64_APP)"
	mkdir -p "$(MACOS_ARM64_CONTENTS)/MacOS" "$(MACOS_ARM64_CONTENTS)/Resources"
	cp build/powder-macos-arm64 "$(MACOS_ARM64_CONTENTS)/MacOS/powder-macos-arm64"
	cp src/Resources/Info-macos-arm64.plist "$(MACOS_ARM64_CONTENTS)/Info.plist"
	cp src/Resources/powder.icns "$(MACOS_ARM64_CONTENTS)/Resources/powder.icns"
