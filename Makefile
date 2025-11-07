# Makefile for OpenFPS - Browser (Emscripten) build

# Compiler
CC = emcc

# Source files
SOURCES = main.cpp

# Output files
OUTPUT = openfps.html
JS_OUTPUT = openfps.js
WASM_OUTPUT = openfps.wasm

# Compiler flags
CFLAGS = -O3 \
	-s USE_GLUT=1 \
	-s FULL_ES2=1 \
	-s ALLOW_MEMORY_GROWTH=1 \
	-s INITIAL_MEMORY=67108864 \
	-s STACK_SIZE=5242880 \
	-DDISABLE_AUDIO

# Emscripten-specific flags
EMFLAGS = --shell-file shell.html \
	--preload-file level1.mod \
	--preload-file level2.mod \
	--preload-file level3.mod \
	--preload-file level1.ent \
	--preload-file level2.ent \
	--preload-file level3.ent \
	--preload-file level1.enm \
	--preload-file level2.enm \
	--preload-file level3.enm \
	--preload-file level1.mat \
	--preload-file level2.mat \
	--preload-file level3.mat \
	--preload-file floor.raw \
	--preload-file rock.raw \
	--preload-file tex1.raw \
	--preload-file tex2.raw \
	--preload-file openfps.mnu \
	--preload-file Death.wav \
	--preload-file Jetpack.wav \
	--preload-file Enemygrumble.wav \
	--preload-file Enemysighting.wav \
	--preload-file Enemyhunting.wav \
	--preload-file Enemyattack.wav \
	--preload-file Gunfire.wav \
	--preload-file PlayerDamage.wav \
	--preload-file EnemyHurt.wav

# Build target
all: $(OUTPUT)

$(OUTPUT): $(SOURCES)
	$(CC) $(CFLAGS) $(SOURCES) -o $(OUTPUT) $(EMFLAGS)

# Clean build files
clean:
	rm -f $(OUTPUT) $(JS_OUTPUT) $(WASM_OUTPUT) openfps.data

# Run a local web server for testing
serve:
	python3 -m http.server 8080

.PHONY: all clean serve
