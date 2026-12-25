# Qadam

Qadam helps a student choose a lesson, practise for the ҰБТ and understand mistakes. The current learning task should be the first thing visible. A returning student should be able to start it with one tap.

## Layout

- Use 16 logical pixels at each edge, 8 between related elements and 24 between sections. Keep the main column at most 460 wide.
- Left-align headings and prompts. Show one primary action on the main teaching surface. Use simple rows and thin separators for secondary actions.
- Keep the Test tab flat through all nested sheets, questions, reviews and results. Leave room for the question above its answer choices. Preserve the learner's scroll position when opening a sheet.
- Keep the five navigation destinations in order. The centre Barys button shows a lock for the entire mock. No keyboard should obscure a sent message.

## Type and colour

Use Rubik for Kazakh, Russian and English. Page titles use 24–26, section titles 18–19, body and action labels 15–16, supporting text 12–14. Use the bundled JetBrains Mono Bold for numbers and timers.

Use `QadamColors` from [the app theme](lib/theme/qadam_theme.dart). Warm paper and deep green form the light palette. A dark green canvas and mint highlights mark the night palette. Terracotta identifies history, blue identifies mathematics and teal identifies reading. Combine colour with a label, icon or underline.

## Barys

Use the local mascot illustrations. Keep the face, paws and tail visible, with the landscape behind the figure. Use the right side for the sun or crescent and reserve the left for the prompt. Respect the system's reduced motion setting.

The student sees their own message in a tinted bubble. Barys replies on the page with an avatar, an explanation and the material reference when available. Start long answers at the question. Show the explanation for a quiz after the student chooses an option.

## Review

Check each tab in both themes. Include a narrow phone, both tutor languages, the open keyboard, a multi-line quiz and a locked mock. Check the release APK on the A32. Confirm bundled fonts work offline and the learner's own progress supplies the numbers.
