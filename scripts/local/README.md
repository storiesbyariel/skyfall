# Skyfall Local

From a full checkout, run `bash scripts/local/build.sh` on Apple silicon with Swift 6.3, the macOS 26 SDK and the official 0.3.1 release in Applications. The script builds a separate ad hoc signed copy under build. It reuses the four hash-checked runtime libraries, the model manifest and the existing local models. The app still requires macOS 27. The local build disables the app updater, automatic model updates and model downloads. Browser actions can still send data. Apply any outbound firewall rules to the new executable before launch.

Quit the original app before trying this one. Skyfall Local has a separate bundle identifier. It imports a limited set of voice, appearance and onboarding preferences once. The model directory and single-instance lock are shared. macOS access must be granted to Skyfall Local separately. A different signature may require granting microphone and control permissions again. To go back, quit the local build and open the original.

* In Settings → Actions, **Keep my pointer free when possible** is on by default. An Accessibility press uses the overlay. Pointer motion alone will not pause it. A physical click, scroll, drag or key can still pause work. For mouse-only operations, Skyfall waits for an idle pointer and attempts to restore its position. The foreground app and keyboard focus remain shared.
* Select the built-in Mac microphone with **Ignore sound from this Mac** and **Speak replies** off for capture independent of the playback device. Echo processing uses the original audio engine.
* A standalone spoken “OpenX.com” means “open X.com”. Say “open OpenX.com” for the other domain. Explicit addresses and typed payloads are unchanged.

Test with a harmless button while moving the pointer and check that a physical click pauses the task. To check audio, move headphones between devices while watching the input level. Verify each playback route with a spoken request.
