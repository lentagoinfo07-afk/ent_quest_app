# Барыс AI

These design notes apply only to the contents of [TutorScreen](lib/tutor/tutor_screen.dart), including its topic and chat history sheets. Other Qadam screens, the bottom navigation and the paragraph entry buttons use the existing app theme.

## Layout

- Use 16 logical pixels at each edge, 8 between related elements and 24 between sections.
- Left-align the main prompt. Give the topic picker one prominent button, followed by a list of six quick actions.
- Show the learner’s question in a tinted bubble. Start long answers at the question and reveal the quiz explanation after the learner picks an option.
- Keep the chat and its history inaccessible during a mock exam.

## Type and colour

Use Rubik for Kazakh and Russian. The tutor title uses 25, section titles 18, body and action labels 15–16, and supporting text 12–14.

The [local tutor theme](lib/tutor/tutor_theme.dart) supplies warm paper and deep green in light mode, with a dark green canvas and mint highlights at night. Terracotta identifies history, blue identifies mathematics and teal identifies reading. Combine colour with a label, icon or underline.

## Barys

Use the local mascot illustrations. Keep the face, paws and tail visible, with the landscape behind the figure. Use the right side for the sun or crescent and reserve the left for the prompt. Respect the system's reduced motion setting.

## Review

Check both tutor languages and themes on narrow phones. Include the keyboard, a multi-line quiz, chat history and a locked mock. Verify that switching tabs leaves the rest of Qadam unchanged.
