# StepQuest Game Mechanics Update

## Overview
The game has been completely revamped to use **step-based movement** instead of continuous animations. The scenes now update ONLY when the user actually walks, and landscapes have been significantly enhanced with more realistic and animated environments.

## Key Changes

### 1. Step-Based Movement System
**File: `lib/providers/game_provider.dart`**

#### Previous System (Removed):
- Continuous animation with `pathSpeed` that decayed over time
- Road automatically scrolled without user input
- Animation ran independently of actual step detection

#### New System:
- **Only moves when user takes a real step**
- `pathOffset` advances by exactly `0.02` per step
- Smooth 100ms animation per step for visual polish
- Scene updates tied directly to pedometer events

**Key Variables:**
- `_stepAnimProgress`: Tracks animation progress (0..1) for each step
- `_isAnimatingStep`: Boolean to control animation state
- `_currentSpeed`: Set based on animation progress, not independently

**Code Flow:**
```
User Takes Step → _onStep() called → _stepAnimProgress = 0
Game Loop _tick() → Animates _stepAnimProgress (0→1) 
→ When complete, _pathOffset advances
→ All collectibles move forward accordingly
```

### 2. Enhanced Environment Painter
**File: `lib/widgets/environment_painter.dart`**

#### New Animated Layers:

**A. Background Animation Layer**
- **Clouds**: Gentle parallax movement (0.2x speed) with varying opacity
- **Birds**: Flying animations with slow parallax (0.15x speed)
- Creates depth and liveliness to the scene

**B. Forest Environment**
- **Three-layer trees**: Far (0.2x), mid (0.4x), close (0.7x) parallax
- **Ground details**: Animated grass
- **Fireflies**: Flickering insects with glow effect and sine-wave animation
- **Fog/mist**: Subtle atmospheric effects

**C. City/Street Environment**
- **Silhouette buildings**: Far layer for depth (0.2x parallax)
- **Mid-buildings**: Detailed with animated lights
- **Window lights**: Flickering animation based on `pathOffset` sine wave
- **Street lights**: Glow animation synchronized with step timing
- **Ground details**: Shop fronts and signs

**D. Beach Environment**
- **Multi-layer waves**: 5 waves with different speeds and opacity
- **Wave animation**: Each layer moves at different rates (1.2x, 1.45x, 1.7x, etc.)
- **Sand texture**: Animated particles
- **Palm trees**: Enhanced with fronds
- **Seagulls**: Flying birds in the sky

**E. Road/Path Improvements**
- **Better perspective**: Wider road edge lines
- **Dashed markings**: Animated center line that moves with steps
- **Lane dividers**: Subtle dash marks on lane lines
- **Edge shadows**: Depth indication
- **Speed lines**: Only show when user is actually moving

### 3. Step-Triggered Visual Feedback

#### Movement Animation:
- Smooth 100ms transition per step (not per frame)
- Collectibles advance smoothly alongside path
- Environment parallax updates in sync with steps
- Creates satisfying tactile feedback for user actions

#### Animated Elements:
- Fireflies flicker (15x faster than speed)
- Window lights pulse (30x the path offset)
- Street lights glow (50x the step burst)
- Waves oscillate at different rates
- Birds animate at gentle speed
- Clouds drift slowly

### 4. Collectible Spawning
- Spawns occur every 3-8 seconds (based on timer)
- Collectibles positioned in realistic lanes (20%-80% width)
- Move forward with each step movement animation
- Removed after traveling beyond screen or collected

## Visual Improvements

### Depth & Parallax System:
| Element | Speed Multiplier | Effect |
|---------|-----------------|--------|
| Clouds | 0.2x | Slow, distant |
| Birds | 0.15x | Very slow, atmospheric |
| Far Trees | 0.2x-0.3x | Background depth |
| Mid Layer | 0.4x-0.6x | Foreground objects |
| Close Layer | 0.7x-0.8x | Immediate foreground |
| Road Details | 1x | Moves with player |

### Scene Variety:
- **Forest**: Dark greens, mist effects, glowing insects
- **City**: Building lights, street lamps, urban feel
- **Beach**: Ocean waves, palm trees, seagulls, sun
- **Village**: Houses, flowers, peaceful atmosphere
- **Highway**: Stars, car headlights, nighttime vibe
- **Mountain**: Snow peaks, layered mountains, scenic

## Performance Optimizations

1. **Reduced Rendering**: Animation only occurs during step
2. **Efficient Parallax**: Uses modulo operations for infinite scrolling
3. **Selective Drawing**: Only draws visible elements
4. **Cached Calculations**: Parallax offsets computed once per frame
5. **Optimized Paint Objects**: Reuse paint instances

## User Experience Flow

```
Game Running → User Takes Step
    ↓
Pedometer detects step → Emits event
    ↓
_onStep() processes:
  - Increment step counter
  - Mark animation start
  - Trigger environment check
  - Save progress
    ↓
_tick() 60fps loop:
  - Animate step progress (0→1 over 100ms)
  - Update collectible positions
  - Update visual elements (lights, fireflies, etc.)
    ↓
User sees smooth animation tied to their action
```

## Files Modified

1. **lib/providers/game_provider.dart**
   - Replaced `_pathSpeed` with `_stepAnimProgress`
   - Changed `_onStep()` to queue animation
   - Updated `_tick()` for step-based movement
   - Removed automatic speed decay

2. **lib/widgets/environment_painter.dart**
   - Added `_drawAnimatedBackgroundLayer()`
   - Added helper methods: `_drawCloud()`, `_drawBird()`
   - Enhanced all environment drawing methods with parallax layers
   - Improved `_drawPath()` with better perspective and animations
   - Added multiple wave layers for beach
   - Enhanced tree drawing with better colors

3. **pubspec.yaml**
   - Updated `vibration: ^1.8.4` → `vibration: ^3.1.8` (v2 embedding support)

## Testing Instructions

1. **Build and Run:**
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

2. **Test Step Detection:**
   - Use accelerometer (real device) or simulation mode
   - Each step should trigger one scene update
   - Scene should NOT move continuously

3. **Test Animations:**
   - Watch for fireflies flickering
   - City windows should flicker randomly
   - Street lights should glow and pulse
   - Beach waves should animate
   - Clouds and birds drift slowly

4. **Test Collectibles:**
   - Appear at random intervals
   - Move forward with each step
   - Tap to collect and see feedback

## Known Limitations

- Simulation mode still uses timer-based steps (can be toggled)
- Some deprecated `withOpacity()` warnings (uses old API)
- Requires Android NDK 27.0+ for optimal plugin compatibility

## Future Enhancements

- Add sound effects synchronized with steps
- Implement weather effects (rain, snow)
- Add character animation synchronized with steps
- Create special event scenes
- Add difficulty progression with environment changes
- Implement power-ups with visual effects
