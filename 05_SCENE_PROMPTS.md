# Scene image prompts (for ChatGPT image generation)

**How to use:** attach `assets/hero-wallpaper.png` as the reference. Paste the STYLE LOCK, then one scene prompt. Check every terminal-panel word for spelling before using an image. Save finished art to `assets/` as `scene-0N-name.png`.

## STYLE LOCK (top of every request)
```
Use the attached image as the strict style and character reference. Match it exactly:
- Gritty hand-inked comic illustration with a painted texture, heavy black shadows, film grain, slightly desaturated.
- Dark wood courtroom setting, smoky haze, dim warm overhead light.
- Floating CRT-style terminal panels with glowing green/cyan monospace text in the corners; red text only for errors.
- Same recurring characters: THE JUDGE (bald, thick black mustache, black sunglasses, big ears, cigar, steepled hands, unimpressed); TWO DEFENSE ATTORNEYS (dark suits, sweating; one with short curly hair, one bald with glasses); THE PRINTER (beige-gray office laser printer with a glowing red warning triangle on its screen, crumpled paper spilling out).
- Caricatured, exaggerated proportions, darkly comic tone, no gore.
- Color palette: black, dark navy, aged wood brown, smoky gray, neon cyan/green terminal glow, red only for errors and title accents.
- 16:9 landscape, 1672x941. Keep important elements away from the edges.
- Any title text in the same chunky pixel/terminal font as "Your Honor," with the red brush-script accent style. Spell every word exactly as written. No logos, no real brand names, no watermarks.
```

## 1. Chapter 1: The Courtroom Crisis → `scene-01-courtroom-crisis.png`
```
Scene: 8:30 AM in a cramped law office next to the courtroom. A frazzled legal assistant (dark blazer, phone pressed to ear, coffee spilling) stands over THE PRINTER, which flashes its red warning triangle. A wall clock reads 8:30. The two attorneys pace in the background, sweating, holding blank paper. Through a doorway, THE JUDGE's silhouette waits in the courtroom.
Top-left terminal panel: "> Print job: ERROR" / "> Hearing: 9:00 AM"
Top-right terminal panel: "[ ] Open ticket BHC-001"
Title text, lower center: "CHAPTER 1: THE COURTROOM CRISIS"
```

## 2. Chapter 2: The Usual Suspects → `scene-02-usual-suspects.png`
```
Scene: A police lineup wall with height-marker lines inside the courtroom. Five caricatured "suspects" stand holding placards: SPOOLER (sleepy guy in a bathrobe), QUEUE (a long line of tiny paper-sheet people), DRIVER (a chauffeur with a cap and keys), PORT (a dock worker with a cargo crate labeled "9100"), EVENT LOG (a court stenographer typing). THE JUDGE leans forward squinting at them through his sunglasses, cigar smoke curling.
Top-left terminal panel: "> Get-Service Spooler" / "Status: Stopped"
Top-right terminal panel: "[ ] Spooler [ ] Queue [ ] Driver [ ] Port [ ] Logs"
Title text: "CHAPTER 2: THE USUAL SUSPECTS"
```

## 3. Chapter 3: The Network Witness → `scene-03-network-witness.png`
```
Scene: A network ROUTER (small black box with antennas and blinking lights, drawn as a character with eyes) sits on the witness stand, one tiny hand on a thick manual, swearing an oath. Beside the stand, a network SWITCH (long flat box with many ports and blinking lights) acts as a court clerk passing envelopes between desks. Ethernet cables run across the floor like ropes. THE JUDGE glares down at the router. The two attorneys watch from behind.
Top-left terminal panel: "> ipconfig /all" / "IPv4: 10.0.2.15" / "Mask: 255.255.255.0"
Top-right terminal panel: "> nslookup google.com" / "DNS: TIMED OUT" (in red)
Title text: "CHAPTER 3: THE NETWORK WITNESS"
```

## 4. Chapter 4: The Printer That Wasn't There → `scene-04-printer-not-there.png`
```
Scene: An empty desk under a single hanging lamp. A white chalk outline in the shape of a printer is drawn on the desk, with yellow evidence markers numbered 1-3. A detective (trench coat, flashlight, back to the viewer) examines a single unplugged Ethernet cable dangling off the desk edge. THE JUDGE watches from the dark background, unamused.
Top-left terminal panel: "> Test-NetConnection 10.0.2.250 -Port 9100"
Top-right terminal panel: "TcpTestSucceeded: False" (in red)
Title text: "CHAPTER 4: THE PRINTER THAT WASN'T THERE"
```

## 5. Chapter 5: Case Dismissed → `scene-05-case-dismissed.png`
```
Scene: Victory moment in the courtroom. THE JUDGE slams his gavel, cigar clenched in a reluctant half-smile. THE PRINTER now shows a GREEN checkmark instead of the red triangle, and a clean, crisp printed page flies up into the light. The two attorneys celebrate, one fist-pumping and one wiping sweat in relief. The smoke haze is lifting; the lighting is slightly warmer than other scenes.
Top-left terminal panel: "> Get-Service Spooler" / "Status: Running" (green)
Top-right terminal panel: "[x] Spooler [x] Queue [x] Driver [x] Network [x] Test Print"
Title text: "CHAPTER 5: CASE DISMISSED"
```

## 6. Ticket card: BHC-001 Resolved → `scene-06-ticket-resolved.png`
```
Scene: Close-up of THE JUDGE's hands (steepled, cigar between fingers) holding a printed support ticket. The ticket reads "TICKET BHC-001" and "STATUS: RESOLVED", with a big red rubber-stamp mark across it reading "CASE CLOSED". Blurred courtroom and smoke behind.
One small terminal panel in the corner: "> Ticket closed" / "> Root cause documented"
No chapter title; the stamp is the focal point.
```

## 7. Lessons Learned (end card) → `scene-07-lessons-learned.png`
```
Scene: Dusk outside the courthouse steps, stone columns, light rain. A silhouetted remote IT technician (hoodie, backpack, laptop under arm with a cyan screen glow) walks down the steps away from the viewer. In a lit courthouse window above, THE JUDGE's silhouette gives a small approving nod. Mood: quiet, earned, cinematic.
Top-left terminal panel: "> lessons-learned.md"
Top-right terminal panel: "> exit_"
Title text: "LESSONS LEARNED"
```

## 8. YouTube thumbnail → `thumbnail.png`
```
Thumbnail composition for YouTube, high contrast, readable at small size. THE JUDGE's face fills the left 45% of the frame (sunglasses, cigar, furious frown, smoke). THE PRINTER sits on the right with an exaggerated, glowing red warning triangle, paper exploding out. Background: dark courtroom with a heavy vignette.
Huge text, max 3 words, top right: "WE CAN'T PRINT!" in red brush-script with a black outline.
No terminal panels except one tiny one bottom-left: "Spooler: Stopped".
```

## 9. GitHub social preview (optional) → `social-preview.png`
```
Wide banner, 1280x640. Same courtroom scene simplified: THE JUDGE centered behind the bench, THE PRINTER below him, the attorneys cropped at the sides. Left third left dark for text overlay. Title text: "Your Honor, We Can't Print!" with the subtitle in small cyan terminal font: "Remote Printer Support & Troubleshooting Lab".
```

## Fix-ups
- Character drift: "Keep THE JUDGE identical to the reference image. Regenerate."
- Bad terminal text: ask for the image without panel text; real text gets overlaid later.
- Technical diagrams (network map, flowchart) are NOT AI images. They're built as SVG in BHC navy/cyan for accuracy.
