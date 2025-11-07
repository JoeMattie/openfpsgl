# Browser Port - Technical Notes

This document describes the technical changes made to port OpenFPS to the browser.

## Changes Made

### 1. Audio System (Disabled)

OpenAL is not well-supported in Emscripten, so all audio code has been wrapped with `#ifndef DISABLE_AUDIO` conditionals:

- All `alSource*()` calls wrapped
- All `alBuffer*()` calls wrapped
- `initializeSounds()` function body wrapped
- `alutInit()` and `alutExit()` in main() wrapped

The game compiles with `-DDISABLE_AUDIO` flag to disable audio. Audio is silenced but the game logic remains intact.

### 2. OpenGL Compatibility

WebGL (used by Emscripten) doesn't support some legacy OpenGL primitives:

**Changed:**
- `GL_POLYGON` → `GL_TRIANGLE_FAN` (for Emscripten builds)
- `GL_QUADS` → `GL_TRIANGLE_FAN` (for Emscripten builds)

**Kept as-is (supported by Emscripten):**
- `GL_LINES`
- `GL_LINE_LOOP` (emulated)
- `gluPerspective()`, `gluLookAt()`, `gluOrtho2D()` (emulated)
- `glutSolidSphere()` (emulated)

### 3. Build System

Created a `Makefile` that:
- Compiles with `emcc` (Emscripten compiler)
- Packages all assets with `--preload-file`
- Uses custom HTML shell (`shell.html`)
- Sets appropriate memory and optimization flags

### 4. File System

All game assets are preloaded into Emscripten's virtual filesystem:
- Level files (.mod, .ent, .enm, .mat)
- Textures (.raw)
- Audio files (.wav) - loaded but not used
- Menu config (.mnu)

The game's existing file I/O code (`ifstream`, `fopen()`, etc.) works unchanged because Emscripten emulates POSIX file operations.

### 5. HTML Interface

Created `shell.html` with:
- Styled game canvas
- Loading progress bar
- Control instructions
- Responsive layout
- Error handling

### 6. Conditional Compilation

Code sections use preprocessor directives for platform-specific behavior:

```cpp
#ifdef __EMSCRIPTEN__
    // Browser-specific code
#else
    // Native platform code
#endif

#ifndef DISABLE_AUDIO
    // Audio code (enabled for native builds)
#endif
```

## What Works

✅ 3D rendering (OpenGL → WebGL translation)
✅ Game logic (physics, collision, AI)
✅ Input (keyboard via GLUT emulation)
✅ Mouse look (pointer lock API)
✅ Menus and console
✅ All three levels
✅ Texture loading
✅ Model loading and animation
✅ Enemy AI

## What Doesn't Work

❌ Audio (OpenAL disabled)
⚠️ Performance may be lower than native (WebGL overhead)

## Future Improvements

### Short-term:
1. **Add Web Audio API** - Replace OpenAL with browser's Web Audio
2. **Optimize rendering** - Profile and optimize WebGL calls
3. **Fix mouse lock** - Handle pointer lock edge cases

### Long-term:
1. **Upgrade to WebGL 2** - Use more modern rendering
2. **Mobile support** - Add touch controls
3. **Fullscreen API** - Add fullscreen toggle button
4. **Save system** - Use localStorage for game saves
5. **Multiplayer** - WebSockets for online play

## Build Configuration

### Memory Settings

```makefile
-s INITIAL_MEMORY=67108864    # 64MB initial heap
-s STACK_SIZE=5242880         # 5MB stack
-s ALLOW_MEMORY_GROWTH=1      # Allow dynamic growth
```

These values were chosen based on the game's memory usage patterns. Adjust if you encounter "out of memory" errors.

### Optimization Levels

- `-O3` - Maximum optimization (recommended for release)
- `-O2` - Good balance of speed and compile time
- `-O0` - No optimization (fastest compile, use for debugging)
- `-Oz` - Optimize for size (smaller download)

### Debug Flags

For debugging, add these flags to the Makefile:

```makefile
-g4                           # Full debug symbols
-s ASSERTIONS=1               # Runtime assertions
-s SAFE_HEAP=1               # Heap access checks
-s STACK_OVERFLOW_CHECK=2    # Stack overflow detection
--source-map-base ./          # Enable source maps
```

## Testing Checklist

When testing the browser build:

- [ ] Game loads without errors
- [ ] All three levels load correctly
- [ ] Player can move (WASD/arrows)
- [ ] Mouse look works (after clicking canvas)
- [ ] Shooting works (left click)
- [ ] Enemies spawn and move correctly
- [ ] Collision detection works
- [ ] Health system works
- [ ] Player can die and respawn
- [ ] Menu system works (ESC)
- [ ] Console works (~)
- [ ] Camera modes work (F1-F4)
- [ ] Textures load correctly
- [ ] No WebGL errors in console

## Known Issues

1. **First-time load is slow** - All assets must download before the game starts
2. **No audio** - Audio system is disabled
3. **Mouse sensitivity** - May differ from native build
4. **Alt-Tab issues** - Pointer lock may not restore properly

## Performance Tips

For better performance:
1. Use Chrome or Edge (best WebGL performance)
2. Close other browser tabs
3. Disable browser extensions
4. Use fullscreen mode
5. Lower game resolution if needed (edit `windowWidth`/`windowHeight` in main.cpp)

## File Size

Typical build output sizes:
- `openfps.wasm` - ~500KB (compiled game)
- `openfps.js` - ~200KB (JavaScript glue code)
- `openfps.data` - ~2MB (game assets)
- `openfps.html` - ~10KB (HTML page)

**Total download:** ~2.7MB

## Browser Compatibility

| Browser | Status | Notes |
|---------|--------|-------|
| Chrome 90+ | ✅ Excellent | Recommended |
| Edge 90+ | ✅ Excellent | Chromium-based |
| Firefox 88+ | ✅ Good | Slightly slower |
| Safari 14+ | ⚠️ Fair | Some rendering issues |
| Mobile browsers | ❌ No | No mouse support |

## Resources

- [Emscripten Documentation](https://emscripten.org/docs/)
- [WebGL Reference](https://developer.mozilla.org/en-US/docs/Web/API/WebGL_API)
- [Porting OpenGL to WebGL](https://emscripten.org/docs/porting/multimedia_and_graphics/OpenGL-support.html)
