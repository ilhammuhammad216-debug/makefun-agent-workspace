# Draft — Locked AI Animation Formula: Milo and the Rain Lantern

**Target bounty:** Best AI Video Formula for Animation — Lock Character, Sound & Quality  
**Status:** Draft only. Not submitted.  
**Purpose:** A repeatable three-scene workflow another creator can reproduce.

## 1. Production specification

- Canvas: vertical 9:16.
- Frame rate: 24 fps.
- Look: polished stylized 3D family animation, soft warm cinematic lighting, expressive but stable character design.
- Scene duration: keep each scene short and consistent; generate separate shots only if the chosen tool cannot reliably render the complete sequence.
- Continuity rule: every scene uses the same character reference image, identical character description, same style block, and same audio identity.
- Seed rule: use one fixed seed only if the selected generator exposes and preserves seed control. If it does not, do not pretend it does; use the same approved reference image and fixed prompt block instead.

## 2. Character lock

**Milo — immutable character sheet**
- Small orange tabby cat.
- Large expressive green eyes.
- Blue knitted scarf with the same shape, weave, and color in every shot.
- Same muzzle, ear shape, stripe placement, body proportions, and fur pattern throughout.
- No clothing, accessories, markings, or anatomy changes beyond the scarf described above.

Create and approve one clean front/three-quarter character reference before scene generation. Reuse that exact reference image in all three scenes. Keep the character description unchanged; append only scene action and environment details.

**Reusable character block**
"Use the exact same Milo character from the supplied reference image: a small orange tabby cat with large green eyes and the same blue knitted scarf. Preserve identical face, eye color, fur stripes, body proportions, scarf design, and scale. Do not redesign, age, recolor, or accessorize the character."

## 3. Visual style lock

**Reusable style block**
"Polished stylized 3D family animation, soft cinematic lighting, tactile knitted fabric and detailed soft fur, gentle expressive motion, clean readable composition, natural depth, consistent proportions, smooth camera movement, no subtitles, no typography, no logos, no watermark."

Keep the same aspect ratio, frame rate, quality preset, lighting language, and motion strength for every scene. Do not change model, style preset, or enhancement settings midway through a sequence.

## 4. Sound lock

- Narration/dialogue: no spoken dialogue is required for this example; Milo communicates through one consistent warm, gentle cat meow.
- Character sound: reuse the same approved meow recording/asset in every scene; do not regenerate a different meow each time.
- Ambience: soft continuous rain, consistent distance and loudness.
- Music: one gentle piano motif, same instrumentation and mood throughout; keep it below the ambience and any character sound.
- Mix: maintain consistent loudness and avoid abrupt cuts. Use the same audio mix template across scenes.
- If a video generator cannot preserve audio identity across shots, generate/attach the sound separately in an editor using the same saved assets.

## 5. Repeatable workflow

1. Read the story and split it into three shots with one clear action each.
2. Create the Milo character sheet and approve it before animation.
3. Save the reference image, character block, style block, and audio assets in a project folder.
4. Generate Scene 1 using the reference image and locked blocks.
5. Review face, eyes, stripes, scarf, body scale, lighting, and motion. Regenerate if identity drifts.
6. Generate Scene 2 with the same reference image and locked blocks; change only the action and required environment state.
7. Generate Scene 3 the same way.
8. Assemble in scene order; reuse the same rain ambience, piano motif, and meow asset.
9. Check continuity frame-to-frame and across cuts. Reject shots with changed scarf, eyes, stripes, anatomy, style, or audio identity.
10. Export the final vertical video at the chosen consistent frame rate and resolution.

## 6. Scene-by-scene application

### Scene 1 — The unlit lantern
**Action:** Milo walks alone through gentle rain. He notices a paper lantern resting nearby; it is not glowing yet.

**Scene prompt:**  
"Scene 1. Milo walks slowly through a quiet rainy garden at dusk and notices a small paper lantern on the wet path. The lantern is completely unlit. Use the exact supplied Milo reference and the locked character and style blocks. Gentle rain falls; Milo's expression is curious and cautious. Slow smooth camera follow, stable anatomy, no sudden motion."

**Sound:** Soft rain bed, a few delicate piano notes, one quiet consistent Milo meow as he notices the lantern.

### Scene 2 — The lantern wakes
**Action:** The lantern glows warm gold; raindrops catch the light and sparkle.

**Scene prompt:**  
"Scene 2. Continue the same moment and preserve the exact Milo design, scale, scarf, lighting language, and 3D style from Scene 1. The paper lantern gradually lights up with a gentle warm golden glow. Nearby raindrops catch the light and shimmer softly. Milo looks amazed. Smooth restrained camera push-in; no character redesign or abrupt visual change."

**Sound:** Same rain ambience and piano motif; a single soft, identical Milo meow. Add a subtle warm magical chime only if it can be mixed consistently.

### Scene 3 — Sharing the light
**Action:** Milo shares the lantern's warm light with his friends under one umbrella.

**Scene prompt:**  
"Scene 3. Preserve the exact same Milo from the reference image, including green eyes, orange tabby markings, body proportions, and blue knitted scarf. Milo stands with his friends beneath one large umbrella, holding the glowing lantern close so everyone shares its warm light. Keep the same soft cinematic 3D style, color palette, rain intensity, and smooth movement. Gentle closing camera pull-back; emotionally warm ending."

**Sound:** Same rain ambience and piano motif continue without a reset. Reuse Milo's identical meow asset; finish with a soft musical resolution.

## 7. Continuity checklist

- [ ] Same reference image used in every scene.
- [ ] Character prompt block unchanged.
- [ ] Same seed used only if supported by the chosen tool.
- [ ] Same aspect ratio, frame rate, style preset, and motion settings.
- [ ] Same rain ambience, piano motif, and Milo meow assets.
- [ ] No subtitles, unintended text, logos, or watermarks.
- [ ] No changed scarf, eye color, fur pattern, anatomy, or proportions.
- [ ] Scene actions match the supplied story exactly.
- [ ] Final cut and audio mix checked from beginning to end.

## 8. Tool-chain notes and honesty

This is a tool-agnostic formula. Before production, record the exact model/version and settings exposed by the selected generator and editor. Do not claim a fixed seed, image-reference strength, native audio consistency, or a resolution preset unless the tool actually exposes it. If the generator lacks reliable character or audio continuity, enforce continuity with a persistent reference image and separately assembled, reused audio assets.

**Current validation status:** written workflow draft only. No rendered video, external generator test, or competition submission has been performed.
