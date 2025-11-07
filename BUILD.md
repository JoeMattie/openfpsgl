# Building OpenFPS for the Browser

This document explains how to compile OpenFPS to run in a web browser using Emscripten.

## Prerequisites

### Install Emscripten

Emscripten is required to compile C++ code to WebAssembly for the browser.

**Option 1: Using emsdk (Recommended)**

```bash
# Clone the emsdk repository
git clone https://github.com/emscripten-core/emsdk.git
cd emsdk

# Download and install the latest SDK tools
./emsdk install latest

# Activate the latest SDK
./emsdk activate latest

# Set up environment variables (run this in each new terminal)
source ./emsdk_env.sh
```

**Option 2: Using Package Manager**

- **Ubuntu/Debian:**
  ```bash
  sudo apt-get install emscripten
  ```

- **macOS (Homebrew):**
  ```bash
  brew install emscripten
  ```

- **Arch Linux:**
  ```bash
  sudo pacman -S emscripten
  ```

### Verify Installation

```bash
emcc --version
```

You should see output showing the Emscripten version (e.g., `3.1.45` or later).

## Building the Game

### Quick Build

From the project root directory:

```bash
make
```

This will:
1. Compile `main.cpp` to WebAssembly
2. Generate `openfps.html`, `openfps.js`, `openfps.wasm`, and `openfps.data`
3. Package all game assets (textures, levels, audio) into `openfps.data`

### Build Options

**Clean build:**
```bash
make clean
make
```

**Adjust optimization level:**
Edit the `Makefile` and change `-O3` to:
- `-O0` - No optimization (faster compile, slower runtime, good for debugging)
- `-O1` - Basic optimization
- `-O2` - More optimization
- `-O3` - Maximum optimization (default)
- `-Oz` - Optimize for size

## Running the Game

### Start a Local Web Server

You **cannot** open `openfps.html` directly in your browser (file:// URLs don't work due to CORS restrictions). You must serve it via HTTP.

**Option 1: Using Python (easiest)**
```bash
make serve
# or manually:
python3 -m http.server 8080
```

**Option 2: Using Node.js**
```bash
npx http-server -p 8080
```

**Option 3: Using PHP**
```bash
php -S localhost:8080
```

### Open in Browser

1. Start the web server (see above)
2. Open your browser to: http://localhost:8080/openfps.html
3. Wait for assets to load (you'll see a progress bar)
4. Click on the canvas to capture the mouse
5. Use the controls displayed on the page to play!

### Supported Browsers

- **Chrome/Edge** (recommended) - Best performance
- **Firefox** - Good performance
- **Safari** - Works, but may have occasional glitches

## Controls

- **W/A/S/D** or **Arrow Keys** - Move
- **Mouse** - Look around
- **Left Click** - Shoot
- **Space** - Jump / Jetpack
- **ESC** - Menu
- **~** - Console
- **F1-F4** - Camera views

## Troubleshooting

### "Module not found" or blank screen
- Make sure you're serving via HTTP, not opening the file directly
- Check the browser console (F12) for errors

### Poor performance / Low FPS
- Use Chrome or Edge for best performance
- Close other browser tabs
- The game uses legacy OpenGL rendering which may be slow in WebGL

### Game doesn't load
- Check that all `.raw`, `.wav`, `.mod`, `.ent`, `.enm`, `.mat`, and `.mnu` files are present
- Look at browser console for missing file errors
- Try rebuilding: `make clean && make`

### Mouse doesn't work
- Click on the canvas to capture the mouse cursor
- Press ESC to release the mouse

## Technical Details

### What Changed from the Original?

1. **Audio disabled by default** - OpenAL is not well supported in browsers. Audio calls are wrapped with `#ifndef DISABLE_AUDIO`
2. **WebGL rendering** - OpenGL calls are translated to WebGL by Emscripten
3. **Asset preloading** - All game files are bundled into a `.data` file and loaded before the game starts
4. **Virtual filesystem** - Emscripten creates a virtual filesystem so file I/O works the same as native

### Build Flags Explained

- `-s USE_GLUT=1` - Use Emscripten's GLUT emulation for WebGL
- `-s FULL_ES2=1` - Enable full OpenGL ES 2.0 support
- `-s ALLOW_MEMORY_GROWTH=1` - Allow dynamic memory growth
- `-s INITIAL_MEMORY=67108864` - 64MB initial memory
- `-s STACK_SIZE=5242880` - 5MB stack size
- `-DDISABLE_AUDIO` - Disable OpenAL audio code

### File Structure After Build

```
openfps.html     - The main HTML page (auto-generated from shell.html)
openfps.js       - JavaScript glue code
openfps.wasm     - The compiled game in WebAssembly
openfps.data     - Packaged game assets
```

## Future Improvements

Potential enhancements for the browser version:

1. **Add Web Audio API** - Reimplement audio using browser's Web Audio API
2. **Touch controls** - Add mobile/tablet support
3. **Fullscreen button** - Add UI control for fullscreen mode
4. **Save system** - Use localStorage for saving progress
5. **WebGL 2** - Upgrade to more modern WebGL 2 rendering
6. **Performance** - Optimize rendering for better browser performance

## License

See main README for license information.
